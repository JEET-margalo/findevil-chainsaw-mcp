#!/bin/bash
# SANS Find Evil! Hackathon - Chainsaw MCP Integration
# Production Installer for SIFT Workstation

set -e

echo "[+] Starting Chainsaw MCP Integration Installer..."

# 1. Install Chainsaw Binary
if ! command -v chainsaw &> /dev/null; then
    echo "[*] Downloading and installing Chainsaw binary..."
    wget https://github.com/WithSecureLabs/chainsaw/releases/download/v2.10.0/chainsaw_x86_64-unknown-linux-gnu.tar.gz
    tar -xvf chainsaw_x86_64-unknown-linux-gnu.tar.gz
    sudo mv chainsaw /usr/local/bin/
    rm chainsaw_x86_64-unknown-linux-gnu.tar.gz
    echo "[+] Chainsaw installed successfully."
else
    echo "[*] Chainsaw is already installed."
fi

# 2. Install Sigma Rules
if [ ! -d "/opt/sigma" ]; then
    echo "[*] Cloning Sigma rules to /opt/sigma..."
    sudo git clone --depth=1 https://github.com/SigmaHQ/sigma.git /opt/sigma
    sudo chown -R $USER:$USER /opt/sigma
    echo "[+] Sigma rules ready."
else
    echo "[*] Sigma rules directory /opt/sigma already exists."
fi

# 3. Update Valhuntir Catalog and Knowledge
# (Assuming this script is run from the root of the project)
echo "[*] Updating Valhuntir catalog and knowledge base..."

# Copy knowledge file
KNOWLEDGE_PATH="$HOME/.vhir/knowledge/timeline/chainsaw.yaml"
mkdir -p $(dirname "$KNOWLEDGE_PATH")
cp packages/forensic-knowledge/data/tools/timeline/chainsaw.yaml "$KNOWLEDGE_PATH"

# Copy catalog update
CATALOG_PATH="$HOME/.vhir/catalog/timeline.yaml"
# This logic assumes we want to merge or overwrite the local config
# For simplicity in this demo, we'll suggest manual verification or provide a clean file
cp packages/sift-mcp/data/catalog/timeline.yaml "$CATALOG_PATH"

echo "[+] Integration Complete!"
echo "To use Chainsaw with Claude Code:"
echo "1. Ensure Sigma rules are at /opt/sigma"
echo "2. Run 'claude' and ask: 'Run chainsaw hunt on /cases/current/evtx/'"
