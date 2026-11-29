# Custom Debian OS — Roadmap

## Phase 1: Base System ✅ (Done)
- [x] Project structure
- [x] Build script with live-build
- [x] Package selection (XFCE desktop)
- [x] System configuration hooks (hostname, users, locales, timezone)
- [x] Branding hooks (GRUB, wallpaper, OS identity)
- [x] Post-install optimization hooks
- [x] Live session + installer placeholder
- [x] Documentation

## Phase 2: Build & Test (Next)
- [ ] Build the ISO on a Debian/Ubuntu machine
- [ ] Test in QEMU
- [ ] Test on real hardware (USB boot)
- [ ] Verify all packages install correctly
- [ ] Test network, audio, graphics drivers

## Phase 3: Installer
- [ ] Integrate Calamares GUI installer
- [ ] Custom partitioning defaults
- [ ] Post-install configuration wizard

## Phase 4: Branding & Polish
- [ ] Custom logo and icon set
- [ ] Custom GRUB theme
- [ ] Custom Plymouth boot splash
- [ ] Custom LightDM greeter theme
- [ ] Default application set refinement

## Phase 5: Security
- [ ] Hardened kernel config
- [ ] AppArmor profiles
- [ ] Firewall defaults (UFW)
- [ ] Disk encryption option (LUKS)
- [ ] Secure Boot support

## Phase 6: ARM Support
- [ ] ARM64 build target
- [ ] Raspberry Pi support
- [ ] U-Boot bootloader config

## Phase 7: Repository & Updates
- [ ] Custom APT repository
- [ ] Update manager GUI
- [ ] Signed packages

## Phase 8: Release
- [ ] Release ISO
- [ ] Documentation website
- [ ] User manual
- [ ] Support forum/wiki
