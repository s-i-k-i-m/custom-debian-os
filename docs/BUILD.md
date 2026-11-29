# Custom Debian OS — Build & Architecture Guide

## Overview

This project builds a custom Debian-based operating system using `live-build`.
The output is a bootable ISO image that can be:
- Tested in a virtual machine (QEMU, VirtualBox, VMware)
- Written to a USB drive (dd, balenaEtcher)
- Used as a Live system or installed to disk

## Architecture

```
┌─────────────────────────────────────────────────────────┐
│                    BUILD PROCESS                         │
│                                                         │
│  ┌──────────┐    ┌───────────┐    ┌──────────────┐     │
│  │ lb config │───▶│ bootstrap │───▶│   chroot     │     │
│  │  (setup)  │    │ (rootfs)  │    │ (customize)  │     │
│  └──────────┘    └───────────┘    └──────────────┘     │
│                                          │              │
│                                          ▼              │
│                                   ┌────────────┐        │
│                                   │   binary    │       │
│                                   │  (ISO out)  │       │
│                                   └────────────┘        │
└─────────────────────────────────────────────────────────┘
```

## Build Stages (live-build)

### 1. `lb config` — Configuration
Sets up build parameters: distribution, architecture, bootloader, etc.

### 2. `lb bootstrap` — Rootfs creation
Uses `debootstrap` to create a minimal Debian root filesystem.

### 3. `lb chroot` — Customization
- Installs packages from `package-lists/`
- Runs hooks from `hooks/*.hook.chroot`
- Injects files from `includes.chroot/`

### 4. `lb binary` — ISO creation
- Compresses rootfs into SquashFS
- Builds initramfs
- Creates bootable ISO with GRUB

## Customization Points

| Component        | File/Directory              | Purpose                    |
|-----------------|-----------------------------|----------------------------|
| Package lists    | `config/package-lists/`     | What packages to install   |
| Chroot hooks     | `config/hooks/*.chroot`     | Scripts run inside rootfs  |
| Binary hooks     | `config/hooks/*.binary`     | Scripts run on ISO layer   |
| Rootfs files     | `config/includes.chroot/`   | Files injected into rootfs |
| ISO files        | `config/includes.binary/`   | Files on ISO boot layer    |
| Preseed          | `config/preseed.cfg`        | Automated install answers  |

## Hooks Order

Hooks run in alphabetical order:
1. `01-system-config.hook.chroot` — Hostname, users, locales, services
2. `02-branding.hook.chroot` — GRUB, wallpaper, OS identity
3. `03-post-install.hook.chroot` — Optimization, cleanup
4. `04-installer.hook.chroot` — Live session setup

## Testing

### QEMU (recommended)
```bash
qemu-system-x86_64 -m 4096 -enable-kvm -cdrom output/custom-os-bookworm-*.iso -boot d
```

### VirtualBox
```bash
VBoxManage createvm --name "custom-os" --ostype Debian_64 --register
VBoxManage modifyvm "custom-os" --memory 4096 --acpi on
VBoxManage storagectl "custom-os" --name "IDE" --add ide
VBoxManage storageattach "custom-os" --storagectl IDE --port 0 --device 0 --type dvddrive --medium output/custom-os-bookworm-*.iso
VBoxManage startvm "custom-os"
```

### USB Drive
```bash
# Find your USB device
lsblk

# Write ISO (replace /dev/sdX with your USB device)
sudo dd if=output/custom-os-bookworm-*.iso of=/dev/sdX bs=4M status=progress conv=fsync
```

## What You Can Customize Next

1. **Desktop Environment**: Swap XFCE for GNOME, KDE, Cinnamon, etc.
2. **Custom Kernel**: Build a kernel optimized for your hardware
3. **Installer**: Integrate Calamares for a proper GUI installer
4. **Repository**: Set up a custom APT repo for your own packages
5. **Plymouth Theme**: Custom boot splash animation
6. **DMARC/Security**: Hardened kernel, AppArmor, SELinux
7. **ARM Support**: Build for Raspberry Pi or ARM SBCs
