# 🗺️ PICXY ARCH OS — Development Roadmap

> Ten phases from foundation to a stable personal release.

## ✅ Phase 1 — Project Foundation

- [x] Inspect development environment
- [x] Create independent GitHub repository
- [x] Create modular repository structure
- [x] Establish technical architecture documentation
- [x] Create build & validation scripts
- [x] Establish testing procedures + CI
- [x] Professional English README

**Deliverable:** Working development foundation — ✅ **Done**

## ✅ Phase 2 — First Bootable ISO

- [x] Configure Archiso profile (profiledef.sh, airootfs, packages, pacman.conf)
- [x] Package lists: base + AMD graphics + networking (multilib enabled)
- [x] Bootloader (systemd-boot UEFI + syslinux BIOS) + linux & linux-lts + amd-ucode
- [x] Branded live environment (hostname, motd, issue, wallpaper, monochrome boot menu)
- [x] ISO build pipeline on GitHub Actions (`iso-build.yml`, Arch container)
- [x] QEMU boot smoke test job (serial console → login prompt)
- [x] First real ISO build ✅ `picxy-arch-os-2026.12.17-x86_64.iso` (1.5 GB)
- [x] QEMU smoke test green ✅ boot reached `picxy login:` (kernel 7.3.9-arch1-1)

**Deliverable:** First bootable PICXY OS Alpha ISO — ✅ **Done** (2026-12-17)

## ⬜ Phase 3 — Base Desktop Session

- [ ] KWin Wayland configuration
- [ ] PICXY desktop session registration
- [ ] SDDM login experience with PICXY branding
- [ ] Session service integration (D-Bus)

**Deliverable:** Working PICXY desktop session

## ⬜ Phase 4 — Core macOS-Inspired Interface

- [ ] PICXY Menu Bar (global menus, status area)
- [ ] PICXY Dock (magnification, indicators, auto-hide)
- [ ] Window decorations (three circular monochrome controls)
- [ ] Launchpad (fullscreen app grid)
- [ ] Spotlight (Meta+Space global search)

**Deliverable:** Functional first-generation PICXY Desktop

## ⬜ Phase 5 — Advanced Desktop

- [ ] Finder (icon / list / column / gallery views, tabs, Quick Look)
- [ ] Mission Control (windows, spaces, gestures)
- [ ] Control Center (real system toggles only)
- [ ] Notification Center (history, grouping, widgets)
- [ ] Lock Screen (secure authentication integration)
- [ ] Touchpad gestures via libinput + KWin

**Deliverable:** Complete primary desktop experience

## ⬜ Phase 6 — System Applications

- [ ] PICXY Settings (macOS-organized, real system changes)
- [ ] PICXY Store (pacman/Flatpak/AUR with source labels)
- [ ] PICXY Update Manager (full system + Flatpak + snapshots)
- [ ] PICXY Welcome · System Monitor · Power Manager · Recovery

**Deliverable:** Integrated PICXY application suite

## ⬜ Phase 7 — Gaming & Creator

- [ ] Steam · Proton · Heroic · Lutris · GameMode · MangoHud · Gamescope
- [ ] 32-bit AMD graphics libraries · Vulkan verification
- [ ] Gaming Hub application
- [ ] Creator suite: Blender, Kdenlive, GIMP, Krita, OBS, Audacity, FFmpeg

**Deliverable:** Functional gaming and creative environment

## ⬜ Phase 8 — Installer & Recovery

- [ ] Calamares (verified Arch integration) or evaluated alternative
- [ ] Btrfs subvolume layout · optional LUKS2
- [ ] Snapper + pacman hooks snapshots (verified workflow)
- [ ] Recovery documentation and tools

**Deliverable:** Installable operating system

## ⬜ Phase 9 — Complete Testing

- [ ] Unit + integration suites green
- [ ] VM installation & boot tests
- [ ] Package/update/recovery tests
- [ ] Physical HP EliteBook 845 G8 validation matrix

**Deliverable:** Verified release candidate

## 🚀 Phase 10 — PICXY OS 1.0

- [ ] Visual consistency pass
- [ ] Boot experience finalization
- [ ] Documentation + release manifest + ISO + checksums

**Deliverable:** PICXY OS 1.0 personal stable release
