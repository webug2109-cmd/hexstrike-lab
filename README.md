text
<div align="center">

# 🐉 HexStrike AI Bug Bounty Lab

**Autonomous AI-powered bug bounty hunting infrastructure.**
*One script. Zero excuses. Built for hunters, not script kiddies.*

![Kali Linux](https://img.shields.io/badge/Kali_Linux-2026.1-blue?style=for-the-badge&logo=kalilinux&logoColor=white)
![HexStrike](https://img.shields.io/badge/HexStrike_AI-v6.0-red?style=for-the-badge)
![Ollama](https://img.shields.io/badge/Ollama-Local_LLM-green?style=for-the-badge)
![Hermes](https://img.shields.io/badge/Hermes_4-8B-purple?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)
![Cost](https://img.shields.io/badge/LLM_Cost-$0.00-brightgreen?style=for-the-badge)

</div>

---

## ⚠️ Legal Disclaimer

> This toolkit is intended **exclusively** for authorized security research, bug bounty programs with explicit scope, and penetration testing engagements where written permission has been obtained.
>
> **Unauthorized use against systems you do not own or have explicit permission to test is illegal and unethical.** The authors accept zero responsibility for misuse. Always stay within scope. Always.

---

## 🧠 What Is This?

A fully automated setup for an **autonomous AI-powered bug bounty lab** built on:

| Component | Role |
|---|---|
| **Kali Linux 2026.1** | Base OS with 150+ security tools |
| **HexStrike AI v6.0** | MCP server orchestrating all security tools |
| **Hermes 4 8B** | Local uncensored LLM via Ollama (free) |
| **Hermes Agent** | AI client connecting LLM ↔ HexStrike MCP |
| **Ollama** | Local LLM runtime — no API costs ever |

The AI agent autonomously runs recon, chains tools, discovers vulnerabilities, and drafts reports — while you sleep.

---

## 🏗️ Architecture
┌─────────────────────────────────────┐
│ Hermes Agent (Brain) │
│ Hermes 4 8B via Ollama │
│ $0/month — fully private │
└──────────────┬──────────────────────┘
│ MCP Protocol
┌──────────────▼──────────────────────┐
│ HexStrike AI v6.0 │
│ 150+ Security Tools Orchestrated │
└──────────────┬──────────────────────┘
│
┌──────────────▼──────────────────────┐
│ Kali Linux Tools │
│ nmap - sqlmap - ffuf - nuclei │
│ metasploit - burpsuite - hydra │
│ amass - subfinder - katana - more │
└─────────────────────────────────────┘

text

---

## 🚀 Quick Start

### Option 1 — VPS Setup (Vultr/Kali, ~$96/mo)

> Full headless Kali VPS, runs 24/7, hunts while you sleep.

```bash
# SSH into your fresh Kali VPS, then:
git clone https://github.com/YOUR_USERNAME/hexstrike-lab.git
cd hexstrike-lab
chmod +x vps-setup.sh
bash vps-setup.sh
```

**Requirements:**
- Vultr Dedicated CPU instance
- Kali Linux 2026.1 (custom ISO)
- 2+ vCPUs | 16GB RAM | 120GB NVMe
- SSH key configured

---

### Option 2 — Local Setup ($0 forever)

> Runs on your own Linux machine or WSL2. Zero cloud costs.

```bash
git clone https://github.com/YOUR_USERNAME/hexstrike-lab.git
cd hexstrike-lab
chmod +x local-setup.sh
bash local-setup.sh
```

**Requirements:**
- Linux / Kali / Ubuntu / WSL2 (Windows)
- 8GB RAM minimum | 16GB recommended
- 50GB free disk space
- Python 3.8+

After install, control everything with:
```bash
bash ~/start-hexstrike.sh   # start all services
bash ~/stop-hexstrike.sh    # stop all services
```

---

## 📦 What Gets Installed

### Both Scripts Install:
- **Ollama** — local LLM runtime
- **Hermes 4 8B** — primary AI model (uncensored, pentest-optimized)
- **Qwen3 8B** — backup model
- **Hermes Agent** — AI client with MCP support
- **HexStrike AI v6.0** — MCP tool server
- **Core recon tools** — nmap, ffuf, gobuster, nuclei, sqlmap, hydra, amass, subfinder, katana, nikto

### VPS Script Also Installs:
- UFW firewall (ports 22 + 8888 only)
- Fail2Ban (SSH brute force protection)
- SSH hardening (key-only auth, no passwords)
- Metasploit Framework
- Burp Suite
- ExploitDB
- Wordlists (rockyou.txt extracted)
- tmux with mouse support
- Systemd services (auto-start on boot)

---

## 🔒 Security Hardening (VPS)

The VPS script automatically applies:
✅ UFW firewall — deny all inbound except ports 22 + 8888
✅ SSH key-only auth — password login disabled
✅ Fail2Ban — 3 failed attempts = 1hr ban
✅ Root login via key only — no password root access
✅ HexStrike API on localhost — not exposed publicly by default

text

> **Additional step after deploy:** In your Vultr firewall panel, restrict port 8888 to your home IP only. Never expose the HexStrike API publicly.

---

## 💰 Cost Breakdown

| Setup | Monthly Cost |
|---|---|
| Vultr VPS (2 vCPU / 16GB) | ~$96/mo |
| Ollama (local LLM runtime) | $0 |
| Hermes 4 8B model | $0 |
| HexStrike AI | $0 |
| **Total LLM/AI costs** | **$0** |
| **Local setup total** | **$0** |

---

## 🛠️ Manual Usage

### Switch AI Models
```bash
# Use Hermes 4 (recommended)
ollama run nous-hermes-4:8b

# Switch to Qwen3
ollama run qwen3:8b

# Pull a new model
ollama pull llama3:8b
```

### Control Services (VPS)
```bash
# HexStrike
systemctl status hexstrike
systemctl restart hexstrike
journalctl -u hexstrike -f   # live logs

# Ollama
systemctl status ollama
systemctl restart ollama
journalctl -u ollama -f

# Check HexStrike API
curl http://localhost:8888/health
```

### Recon Workflow Example
```bash
# Manual tool run
nmap -sV -sC -p- target.com

# Via HexStrike API
curl -X POST http://localhost:8888/run \
  -H "Content-Type: application/json" \
  -d '{"tool": "nmap", "target": "target.com", "flags": "-sV -p 80,443"}'
```

---

## 📁 Repo Structure
hexstrike-lab/
├── vps-setup.sh # VPS installation script (Kali/Vultr)
├── local-setup.sh # Local installation script (Linux/WSL2)
├── configs/
│ ├── hermes.yaml # Hermes Agent config template
│ ├── hexstrike.conf # HexStrike config template
│ └── firewall.rules # UFW rules reference
├── scripts/
│ ├── start-hexstrike.sh
│ ├── stop-hexstrike.sh
│ └── update-models.sh # Pull latest Ollama models
└── README.md

text

---

## 🔧 Troubleshooting

**HexStrike not starting:**
```bash
journalctl -u hexstrike -n 50
# Check if port 8888 is in use:
ss -tlnp | grep 8888
```

**Ollama model not loading:**
```bash
ollama list          # check installed models
ollama pull nous-hermes-4:8b  # re-pull if missing
free -h              # check available RAM
```

**SSH locked out:**
```bash
# Use Vultr VNC console to fix:
# Vultr Dashboard → Instance → View Console
systemctl start ssh
ufw allow 22/tcp
```

**Out of disk space:**
```bash
df -h
# Ollama models are in ~/.ollama/models/
# Remove unused models:
ollama rm qwen3:8b
```

---

## 🗺️ Roadmap

- [ ] Add automated scope management
- [ ] Nuclei template auto-updater
- [ ] Slack/Telegram notification on vuln found
- [ ] Docker version for clean environment isolation
- [ ] Windows native setup script
- [ ] Auto-generate HackerOne/Bugcrowd report templates

---

## 🤝 Contributing

PRs welcome. If you find a bug, fix it and submit. If you add a tool integration, document it. Keep it clean, keep it ethical.

---

## 📖 Resources

- [HexStrike AI GitHub](https://github.com/0x4m4/hexstrike-ai)
- [Nous Research Hermes 4](https://nousresearch.com)
- [Ollama](https://ollama.com)
- [Kali Linux](https://www.kali.org)
- [NahamSec — Bug Bounty 2026](https://www.youtube.com/@NahamSec)

---

<div align="center">

**Built by hunters, for hunters.**
*Stay in scope. Stay legal. Get paid.*

</div>