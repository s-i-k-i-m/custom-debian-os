#!/bin/bash
# ============================================================
# Custom Debian OS — FAST BUILD (minimal)
# Uses only essential packages for quick testing
# Build time: ~10-15 minutes instead of 30-120
# ============================================================

set -e

PROJECT_NAME="custom-os"
DEBIAN_VERSION="bookworm"
ARCH="amd64"
OUTPUT_DIR="output"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Custom Debian OS — FAST BUILD${NC}"
echo -e "${GREEN}  Base: Debian ${DEBIAN_VERSION} (${ARCH})${NC}"
echo -e "${GREEN}  Minimal packages only${NC}"
echo -e "${GREEN}========================================${NC}"

if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERROR] Please run as root (use sudo).${NC}"
    exit 1
fi

# --- Find project root ---
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"

# --- Clean previous build ---
BUILD_DIR="build-${PROJECT_NAME}"
echo -e "${YELLOW}[1/6] Cleaning previous build...${NC}"
lb clean --purge 2>/dev/null || true
rm -rf "$BUILD_DIR"

# Remove Ubuntu defaults that interfere with Debian builds
if [ -f /etc/live/build.conf ]; then
    echo "  Removing Ubuntu defaults from /etc/live/build.conf..."
    echo "" > /etc/live/build.conf
fi

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# --- lb config (minimal) ---
echo -e "${YELLOW}[2/6] Configuring live-build...${NC}"
lb config \
    --distribution "$DEBIAN_VERSION" \
    --architecture "$ARCH" \
    --debian-installer none \
    --iso-volume "$PROJECT_NAME" \
    --iso-application "$PROJECT_NAME" \
    --bootloader grub \
    --chroot-filesystem squashfs \
    --archive-areas "main contrib non-free non-free-firmware" \
    --apt recommends \
    --mirror-bootstrap "http://deb.debian.org/debian/" \
    --mirror-chroot "http://deb.debian.org/debian/" \
    --mirror-binary "http://deb.debian.org/debian/" \
    --parent-mirror-bootstrap "http://deb.debian.org/debian/" \
    --parent-mirror-chroot "http://deb.debian.org/debian/" \
    --parent-mirror-binary "http://deb.debian.org/debian/" \
    --mode debian

mkdir -p config/hooks config/package-lists config/includes.chroot config/includes.binary

# --- Copy MINIMAL package list only ---
echo -e "${YELLOW}[3/6] Copying minimal package list...${NC}"
if [ -f "$CONFIG_DIR/package-lists/custom-os-minimal.list.chroot" ]; then
    cp "$CONFIG_DIR/package-lists/custom-os-minimal.list.chroot" config/package-lists/
    sed -i 's/\r$//' config/package-lists/custom-os-minimal.list.chroot
    echo -e "${GREEN}  Minimal package list loaded (~30 packages)${NC}"
else
    echo -e "${RED}[ERROR] Minimal package list not found!${NC}"
    exit 1
fi

# --- Copy hooks (simplified) ---
echo -e "${YELLOW}[4/6] Copying hooks...${NC}"
if [ -d "$CONFIG_DIR/hooks" ]; then
    cp -r "$CONFIG_DIR/hooks/"* config/hooks/ 2>/dev/null || true
    chmod +x config/hooks/*.hook.chroot 2>/dev/null || true
    for hook in config/hooks/*.hook.chroot; do
        [ -f "$hook" ] && sed -i 's/\r$//' "$hook"
    done
fi

# --- Build ---
echo -e "${YELLOW}[5/6] Building (this should take 10-15 min)...${NC}"
echo -e "${YELLOW}  Step 1/3: bootstrap (debootstrap)...${NC}"
lb bootstrap

echo -e "${YELLOW}  Step 2/3: chroot (install packages + hooks)...${NC}"
lb chroot

echo -e "${YELLOW}  Step 3/3: binary (create ISO)...${NC}"
lb binary

# --- Output ---
echo -e "${YELLOW}[6/6] Collecting output...${NC}"
mkdir -p "../$OUTPUT_DIR"

ISO_FILE=$(find . -name "*.iso" -type f | head -1)
if [ -n "$ISO_FILE" ]; then
    cp "$ISO_FILE" "../$OUTPUT_DIR/${PROJECT_NAME}-minimal-$(date +%Y%m%d).iso"
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  BUILD SUCCESSFUL!${NC}"
    echo -e "${GREEN}  ISO: output/${PROJECT_NAME}-minimal-$(date +%Y%m%d).iso${NC}"
    echo -e "${GREEN}========================================${NC}"
else
    echo -e "${RED}[ERROR] No ISO file found.${NC}"
    exit 1
fi
