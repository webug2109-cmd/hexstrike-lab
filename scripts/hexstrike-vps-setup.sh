#!/bin/bash
# ============================================
# HexStrike AI Lab - VPS Setup Script
# Kali Linux | Vultr | ~$96/mo
# ============================================

set -e
RED='\033[0;31m'; GREEN='\033[0;32m'
YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
info() { echo -e "${CYAN}[*]${NC} $1"; }

# 1. SYSTEM UPDATE
log "Updating system..."
apt update -y && apt upgrade -y
apt install -y curl wget git python3 python3-pip python3-venv \
    ufw fail2ban htop tmux net-tools unzip \
    nmap sqlmap hydra nikto gobuster ffuf nuclei \
    metasploit-framework burpsuite amass subfinder \
    exploitdb wordlists john hashcat katana

# 2. FIREWALL
log "Configuring UFW firewall..."
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 8888/tcp
ufw --force enable

# 3. HARDEN SSH
log "Hardening SSH..."
sed -i 's/.*PermitRootLogin.*/PermitRootLogin prohibit-password/' /etc/ssh/sshd_config
sed -i 's/.*PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
systemctl restart ssh

# 4. FAIL2BAN
log "Setting up Fail2Ban..."
systemctl enable fail2ban && systemctl start fail2ban
cat > /etc/fail2ban/jail.local <<EOF
[sshd]
enabled = true
port = ssh
maxretry = 3
bantime = 3600
findtime = 600
EOF
systemctl restart fail2ban

# 5. OLLAMA + HERMES
log "Installing Ollama..."
curl -fsSL https://ollama.com/install.sh | sh

cat > /etc/systemd/system/ollama.service <<EOF
[Unit]
Description=Ollama LLM Server
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/ollama serve
Restart=always
RestartSec=3
Environment=OLLAMA_HOST=0.0.0.0:11434

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable ollama
systemctl start ollama
sleep 5

info "Pulling Hermes 4 8B (this takes a few minutes)..."
ollama pull nous-hermes-4:8b
info "Pulling Qwen3 8B as backup..."
ollama pull qwen3:8b

# 6. HERMES AGENT
log "Installing Hermes Agent..."
pip3 install hermes-agent 2>/dev/null || warn "Install hermes-agent manually if this fails"

mkdir -p ~/.hermes
cat > ~/.hermes/config.yaml <<EOF
model: nous-hermes-4:8b
providers:
  ollama:
    base_url: http://localhost:11434
    enabled: true
mcp_servers:
  hexstrike:
    transport: sse
    url: http://localhost:8888
memory:
  enabled: true
EOF

# 7. HEXSTRIKE AI
log "Installing HexStrike AI..."
if ! apt install -y hexstrike-ai 2>/dev/null; then
    warn "Falling back to GitHub install..."
    cd /opt
    git clone https://github.com/0x4m4/hexstrike-ai.git
    cd hexstrike-ai
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    deactivate
fi

cat > /etc/systemd/system/hexstrike.service <<EOF
[Unit]
Description=HexStrike AI MCP Server
After=network.target ollama.service

[Service]
Type=simple
WorkingDirectory=/opt/hexstrike-ai
ExecStart=/usr/bin/python3 /opt/hexstrike-ai/hexstrike_server.py --port 8888
Restart=always
RestartSec=5
Environment=OLLAMA_BASE_URL=http://localhost:11434

[Install]
WantedBy=multi-user.target
EOF

systemctl daemon-reload
systemctl enable hexstrike
systemctl start hexstrike

# 8. TMUX + WORDLISTS
cat > ~/.tmux.conf <<EOF
set -g mouse on
set -g history-limit 50000
bind | split-window -h
bind - split-window -v
EOF
gunzip /usr/share/wordlists/rockyou.txt.gz 2>/dev/null || true

# 9. STATUS
VPS_IP=$(curl -s ifconfig.me)
echo ""
echo -e "${CYAN}==========================================${NC}"
echo -e "${GREEN}   HEXSTRIKE VPS LAB — READY 🎯${NC}"
echo -e "${CYAN}==========================================${NC}"
systemctl is-active ollama   && log "Ollama:    RUNNING ✅" || warn "Ollama:    DOWN ❌"
systemctl is-active hexstrike && log "HexStrike: RUNNING ✅" || warn "HexStrike: DOWN ❌"
systemctl is-active fail2ban && log "Fail2Ban:  RUNNING ✅" || warn "Fail2Ban:  DOWN ❌"
echo ""
info "HexStrike API → http://${VPS_IP}:8888"
info "Ollama API    → http://localhost:11434"
info "SSH in        → ssh root@${VPS_IP}"
echo ""
warn "Lock port 8888 to YOUR IP only in Vultr firewall panel!"
echo -e "${CYAN}==========================================${NC}"