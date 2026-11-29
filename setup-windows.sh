#!/bin/bash
# ============================================================
# Helper: Setup WSL + Build environment
# Run this script on Windows (Git Bash)
# This guides you through the process
# ============================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}========================================${NC}"
echo -e "${CYAN}  Custom OS — Build Helper for Windows${NC}"
echo -e "${CYAN}========================================${NC}"
echo ""

PROJECT_PATH="C:/Users/farbod/Desktop/New folder/os"

# --- Step 1: Check WSL ---
echo -e "${YELLOW}[Step 1] Checking WSL installation...${NC}"
echo ""
echo "  WSL is Windows Subsystem for Linux."
echo "  You need it to build the Debian ISO on Windows."
echo ""

# Check if wsl is available
if command -v wsl.exe &>/dev/null || [ -f "/c/Windows/system32/wsl.exe" ]; then
    echo -e "${GREEN}  WSL binary found!${NC}"
    echo ""
    echo "  To install Ubuntu on WSL, open PowerShell as Administrator and run:"
    echo ""
    echo -e "${CYAN}    wsl --install -d Ubuntu-22.04${NC}"
    echo ""
    echo "  After restart, open Ubuntu, set your username/password,"
    echo "  then come back and run this script again."
    echo ""
else
    echo -e "${RED}  WSL not found.${NC}"
    echo ""
    echo "  To enable WSL, open PowerShell as Administrator and run:"
    echo ""
    echo -e "${CYAN}    wsl --install${NC}"
    echo ""
    echo "  Then restart your computer and run:"
    echo -e "${CYAN}    wsl --install -d Ubuntu-22.04${NC}"
    echo ""
fi

# --- Step 2: Show WSL commands ---
echo -e "${YELLOW}[Step 2] Once WSL+Ubuntu is ready, run these commands:${NC}"
echo ""
echo -e "${CYAN}  # Inside Ubuntu terminal:${NC}"
echo ""
echo -e "  # Copy project to WSL"
echo -e "  cp -r '/mnt/c/Users/farbod/Desktop/New folder/os' ~/projects/custom-os"
echo -e "  cd ~/projects/custom-os"
echo ""
echo -e "  # Install build tools"
echo -e "  sudo apt update"
echo -e "  sudo apt install -y live-build debootstrap squashfs-tools \\"
echo -e "    xorriso grub-pc-bin grub-efi-amd64-bin"
echo ""
echo -e "  # Build the ISO"
echo -e "  sudo ./build.sh"
echo ""
echo -e "  # Copy ISO back to Windows"
echo -e "  cp output/*.iso /mnt/c/Users/farbod/Desktop/"
echo ""

# --- Step 3: Alternative ---
echo -e "${YELLOW}[Step 3] Alternative: Docker${NC}"
echo ""
echo "  If you have Docker Desktop installed:"
echo ""
echo -e "${CYAN}  cd \"${PROJECT_PATH}\"${NC}"
echo -e "${CYAN}  docker run --rm -v \"${PROJECT_PATH}:/build\" -w /build debian:bookworm bash -c '${NC}"
echo -e "${CYAN}    apt-get update && apt-get install -y live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin &&${NC}"
echo -e "${CYAN}    chmod +x build.sh && ./build.sh${NC}"
echo -e "${CYAN}  '${NC}"
echo ""

# --- Step 4: Testing ---
echo -e "${YELLOW}[Step 4] Testing the ISO${NC}"
echo ""
echo "  Option A: VirtualBox"
echo "    1. Install VirtualBox from https://virtualbox.org"
echo "    2. New VM → Linux → Debian (64-bit)"
echo "    3. Mount the ISO as CD"
echo "    4. Start VM"
echo ""
echo "  Option B: USB boot"
echo "    1. Install balenaEtcher from https://etcher.balena.io"
echo "    2. Select ISO file"
echo "    3. Select USB drive"
echo "    4. Click Flash"
echo "    5. Boot from USB"
echo ""

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Full guide: docs/USAGE-FA.md${NC}"
echo -e "${GREEN}========================================${NC}"
