<div align="center">

# 🧱 Custom Debian OS

**A reproducible Debian 12 “bookworm” live ISO, assembled with `live-build`.**

[![Base](https://img.shields.io/badge/base-Debian%2012%20bookworm-a80030?logo=debian&logoColor=white)](https://www.debian.org/)
[![Tool](https://img.shields.io/badge/builder-live--build-2ea043)](#)
[![Arch](https://img.shields.io/badge/arch-amd64-4c8eda)](#)
[![Boot](https://img.shields.io/badge/boot-GRUB%20(BIOS%20%2B%20UEFI)-8957e5)](#)

[English](README.md) · [فارسی](README.fa.md)

</div>

---

A clean, scripted Debian live image: one command bootstraps the rootfs, applies branding
and system hooks, builds a squashfs, and produces a bootable ISO with GRUB for both BIOS
and UEFI.

## ✨ What it does

`build.sh` runs an 8-step pipeline:

| Step | Action |
|---|---|
| 1 | Install `live-build`, `debootstrap`, `squashfs-tools`, `xorriso`, GRUB packages |
| 2 | Prepare a clean build directory |
| 3 | `lb config` — bookworm, amd64, GRUB, squashfs, `main contrib non-free non-free-firmware` |
| 4 | Copy `config/` (package lists, hooks, chroot/binary includes) and fix CRLF |
| 5 | `lb bootstrap` |
| 6 | `lb chroot` — install packages and run hooks |
| 7 | `lb binary` — squashfs + ISO |
| 8 | Copy the ISO to `output/` with a date stamp |

## 🚀 Build

```bash
sudo apt install live-build debootstrap squashfs-tools xorriso
sudo ./build.sh
```

Output: `output/custom-os-bookworm-YYYYMMDD.iso`

Requirements: Debian/Ubuntu host, root, ~10 GB free.

## 🗂 Project layout

```
custom-debian-os/
├── build.sh                                   # 8-step build pipeline
├── build-fast.sh                              # quicker variant
├── setup-windows.sh                           # helper for a Windows host
├── config/
│   ├── hooks/01-system-config.hook.chroot     # users, locale, services
│   ├── hooks/02-branding.hook.chroot          # os-release, issue, motd
│   ├── hooks/03-post-install.hook.chroot      # post-install tweaks
│   ├── hooks/04-installer.hook.chroot         # installer bits
│   ├── package-lists/custom-os.list.chroot    # package selection
│   ├── package-lists/custom-os-minimal.list.chroot
│   └── preseed.cfg                            # unattended installer answers
├── docs/
│   ├── BUILD.md
│   ├── ROADMAP.md
│   └── USAGE-FA.md                            # راهنمای فارسی
└── output/                                    # generated ISOs (git-ignored)
```

## 🎛 Customization

- **Packages:** `config/package-lists/*.list.chroot`
- **Identity:** `config/hooks/02-branding.hook.chroot`
- **System defaults:** `config/hooks/01-system-config.hook.chroot`
- **Installer:** `config/preseed.cfg`
- **Boot:** `lb config` flags inside `build.sh`

## 📝 Notes

- The build is Debian-only; on Windows use WSL.
- CRLF line endings in hooks/package lists are normalized automatically.
- `lb clean --purge` is called before every rebuild to avoid stale state.

## 📄 License

No license file yet — consider adding one (MIT or Apache-2.0 are good defaults).
