#!/bin/bash
# ============================================
# HexStrike AI Lab - LOCAL Setup Script
# Linux / WSL2 | $0 cost
# Requires: 16GB RAM minimum, 50GB free disk
# ============================================

set -e
RED='\033[0;31m'; GREEN='\033[0;32m'
YELLOW='\033[1;33m'; CYAN='\033[0;36m'; NC='\033[0m'

log() { echo -e "${GREEN}[+]${NC} $1"; }
warn() { echo -e "${YELLOW}[!]${NC} $1"; }
info() { echo -e "${CYAN}[*]${NC} $1"; }

# DETECT OS
OS=$(grep -Ei 'debian|ubuntu|kali' /etc/os-release 2>/dev/null | head -1)
PKG_MGR="apt"
command -v apt &>/dev/null || { err "This script requires a Debian/Ubuntu/Kali based system or WSL2"; exit 1; }

# CHECK RAM
TOTAL_RAM=$(free -g | awk '/^Mem:/{print $2}')
if [ "$TOTAL_RAM" -lt 8 ]; then
    warn "You have ${TOTAL_RAM}GB RAM. Minimum 8GB required, 16GB recommended."
    read -p "Continue anyway? (y/N): " yn
    [[ "$yn" != "y" ]] && exit 1
fi
log "RAM check passed: ${TOTAL_RAM}GB detected."

# 1. DEPENDENCIES
log "Installing dependencies..."
sudo apt update -y
sudo apt install -y curl wget git python3 python3-pip python3-venv \
    tmux htop net-tools unzip nmap sqlmap nikto gobuster ffuf \
    hydra john hashcat

# 2. OLLAMA (Local LLM Runtime)
log "Installing Ollama..."
curl -fsSL https://ollama.com/install.sh | sh

# Start Ollama in background
ollama serve &>/tmp/ollama.log &
OLLAMA_PID=$!
sleep 5
log "Ollama started (PID: $OLLAMA_PID)"

# Pull model based on available RAM
if [ "$TOTAL_RAM" -ge 16 ]; then
    info "16GB+ RAM detected — pulling Hermes 4 8B..."
    ollama pull nous-hermes-4:8b
    DEFAULT_MODEL="nous-hermes-4:8b"
elif [ "$TOTAL_RAM" -ge 8 ]; then
    info "8-16GB RAM detected — pulling Hermes 3 4B (lighter model)..."
    ollama pull nous-hermes3:4b
    DEFAULT_MODEL="nous-hermes3:4b"
fi

log "Model ready: $DEFAULT_MODEL"

# 3. HERMES AGENT
log "Installing Hermes Agent..."
pip3 install hermes-agent 2>/dev/null || warn "Install hermes-agent manually if this fails"

mkdir -p ~/.hermes
cat > ~/.hermes/config.yaml <<EOF
model: ${DEFAULT_MODEL}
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
log "Hermes Agent configured."

# 4. HEXSTRIKE AI
log "Installing HexStrike AI..."
mkdir -p ~/tools && cd ~/tools

if command -v apt &>/dev/null && apt-cache show hexstrike-ai &>/dev/null; then
    sudo apt install -y hexstrike-ai
    log "HexStrike installed via apt."
else
    warn "Installing from GitHub..."
    git clone https://github.com/0x4m4/hexstrike-ai.git
    cd hexstrike-ai
    python3 -m venv venv
    source venv/bin/activate
    pip install -r requirements.txt
    deactivate
    cd ~/tools
fi

# 5. CREATE LAUNCHER SCRIPTS
log "Creating launcher scripts..."

# Start everything with one command
cat > ~/start-hexstrike.sh <<'EOF'
#!/bin/bash
echo "[*] Starting Ollama..."
ollama serve &>/tmp/ollama.log &
sleep 4

echo "[*] Starting HexStrike AI..."
cd ~/tools/hexstrike-ai
source venv/bin/activate
python3 hexstrike_server.py --port 8888 &>/tmp/hexstrike.log &
deactivate

echo "[*] Starting Hermes Agent..."
hermes-agent &>/tmp/hermes.log &

echo ""
echo "✅ All services running locally:"
echo "   HexStrike API → http://localhost:8888"
echo "   Ollama API    → http://localhost:11434"
echo ""
echo "To stop everything: bash ~/stop-hexstrike.sh"
EOF

# Stop everything
cat > ~/stop-hexstrike.sh <<'EOF'
#!/bin/bash
echo "[*] Stopping all HexStrike services..."
pkill -f "ollama serve" 2>/dev/null
pkill -f "hexstrike_server" 2>/dev/null
pkill -f "hermes-agent" 2>/dev/null
echo "✅ All stopped."
EOF

chmod +x ~/start-hexstrike.sh ~/stop-hexstrike.sh

# 6. TMUX CONFIG
cat > ~/.tmux.conf <<EOF
set -g mouse on
set -g history-limit 50000
bind | split-window -h
bind - split-window -v
EOF

# 7. STATUS
echo ""
echo -e "\033[0;36m==========================================${NC}"
echo -e "\033[0;32m   HEXSTRIKE LOCAL LAB — READY 🎯\033[0m"
echo -e "\033[0;36m==========================================${NC}"
echo ""
echo -e "\033[0;36m[*]\033[0m Model loaded: ${DEFAULT_MODEL}"
echo -e "\033[0;36m[*]\033[0m To start everything: bash ~/start-hexstrike.sh"
echo -e "\033[0;36m[*]\033[0m To stop everything:  bash ~/stop-hexstrike.sh"
echo ""
echo -e "\033[1;33m[!]\033[0m Total cost: \$0.00/month 💀"
echo -e "\033[0;36m==========================================${NC}"