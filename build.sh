#!/bin/bash
# ============================================================
# Custom Debian OS Builder
# Base: Debian 12 (Bookworm)
# Method: live-build
# ============================================================

set -e

# --- Configuration ---
PROJECT_NAME="custom-os"
DEBIAN_VERSION="bookworm"
ARCH="amd64"
OUTPUT_DIR="output"

# --- Colors ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}========================================${NC}"
echo -e "${GREEN}  Custom Debian OS Builder${NC}"
echo -e "${GREEN}  Base: Debian ${DEBIAN_VERSION} (${ARCH})${NC}"
echo -e "${GREEN}========================================${NC}"

# --- Check root ---
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}[ERROR] Please run as root (use sudo).${NC}"
    exit 1
fi

# --- Check dependencies ---
echo -e "${YELLOW}[1/8] Checking dependencies...${NC}"
DEPS=(live-build debootstrap squashfs-tools xorriso grub-pc-bin grub-efi-amd64-bin)
for dep in "${DEPS[@]}"; do
    if ! dpkg -l | grep -q "^ii  $dep"; then
        echo -e "${YELLOW}  Installing $dep...${NC}"
        apt-get install -y "$dep"
    else
        echo -e "${GREEN}  OK: $dep${NC}"
    fi
done

# Also install debian-archive-keyring for debootstrap to work with Debian repos
apt-get install -y debian-archive-keyring 2>/dev/null || true

# --- Setup build directory ---
BUILD_DIR="build-${PROJECT_NAME}"
echo -e "${YELLOW}[2/8] Setting up build directory...${NC}"

if [ -d "$BUILD_DIR" ]; then
    echo -e "${YELLOW}  Cleaning previous build...${NC}"
    lb clean --purge 2>/dev/null || true
    rm -rf "$BUILD_DIR"
fi

# Remove Ubuntu defaults that interfere with Debian builds
if [ -f /etc/live/build.conf ]; then
    echo -e "${YELLOW}  Clearing Ubuntu defaults from /etc/live/build.conf...${NC}"
    echo "" > /etc/live/build.conf
fi

mkdir -p "$BUILD_DIR"
cd "$BUILD_DIR"

# --- Initialize live-build ---
echo -e "${YELLOW}[3/8] Initializing live-build config...${NC}"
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

# Ensure config subdirs exist (some live-build versions don't create all)
mkdir -p config/hooks config/package-lists config/includes.chroot config/includes.binary

# --- Copy custom config ---
echo -e "${YELLOW}[4/8] Copying custom configurations...${NC}"

# Find the project root (parent of build dir)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CONFIG_DIR="$SCRIPT_DIR/config"

echo "  Project root: $SCRIPT_DIR"
echo "  Config dir:   $CONFIG_DIR"

if [ ! -d "$CONFIG_DIR" ]; then
    echo -e "${RED}[ERROR] Config directory not found at: $CONFIG_DIR${NC}"
    echo "  Make sure you are running build.sh from the project root."
    exit 1
fi

# Copy package lists
if [ -d "$CONFIG_DIR/package-lists" ]; then
    cp -r "$CONFIG_DIR/package-lists/"* config/ 2>/dev/null || true
    # Fix Windows line endings
    for pkglist in config/package-lists/*.list.chroot; do
        [ -f "$pkglist" ] && sed -i 's/\r$//' "$pkglist"
    done
fi

# Copy hooks
if [ -d "$CONFIG_DIR/hooks" ]; then
    cp -r "$CONFIG_DIR/hooks/"* config/hooks/ 2>/dev/null || true
    chmod +x config/hooks/*.hook.chroot 2>/dev/null || true
    # Fix Windows line endings (CRLF -> LF)
    for hook in config/hooks/*.hook.chroot; do
        [ -f "$hook" ] && sed -i 's/\r$//' "$hook"
    done
fi

# Copy chroot includes (files injected into rootfs)
if [ -d "$CONFIG_DIR/includes.chroot" ]; then
    cp -r "$CONFIG_DIR/includes.chroot/"* config/ 2>/dev/null || true
fi

# Copy binary includes (files for ISO layer)
if [ -d "$CONFIG_DIR/includes.binary" ]; then
    cp -r "$CONFIG_DIR/includes.binary/"* config/ 2>/dev/null || true
fi

# --- Build ---
echo -e "${YELLOW}[5/8] Building rootfs (this takes a while)...${NC}"
lb bootstrap

echo -e "${YELLOW}[6/8] Building chroot and installing packages...${NC}"
lb chroot

echo -e "${YELLOW}[7/8] Building binary (ISO image)...${NC}"
lb binary

# --- Output ---
echo -e "${YELLOW}[8/8] Collecting output...${NC}"
mkdir -p "../$OUTPUT_DIR"

ISO_FILE=$(find . -name "*.iso" -type f | head -1)
if [ -n "$ISO_FILE" ]; then
    cp "$ISO_FILE" "../$OUTPUT_DIR/${PROJECT_NAME}-${DEBIAN_VERSION}-$(date +%Y%m%d).iso"
    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}  BUILD SUCCESSFUL!${NC}"
    echo -e "${GREEN}  ISO: $OUTPUT_DIR/${PROJECT_NAME}-${DEBIAN_VERSION}-$(date +%Y%m%d).iso${NC}"
    echo -e "${GREEN}========================================${NC}"
else
    echo -e "${RED}[ERROR] No ISO file found. Build may have failed.${NC}"
    exit 1
fi
