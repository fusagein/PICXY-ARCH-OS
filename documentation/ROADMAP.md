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

## ✅ Phase 3 — Base Desktop Session

- [x] KWin Wayland configuration (`kwinrc`, monochrome defaults)
- [x] PICXY desktop session (`picxy-session` + wayland-sessions entry)
- [x] SDDM with automatic login into the PICXY session
- [x] First-gen PICXY Menu Bar (C++/Qt6 + layer-shell): PICXY menu, app launcher + search, clock
- [x] Original monochrome wallpaper via swaybg (layer-shell)
- [x] PipeWire audio + BlueZ bluetooth enabled in the live image
- [x] Verified end-to-end in QEMU: login → autologin → session → wallpaper → menu bar (screenshot captured)

**Deliverable:** Working PICXY desktop session — ✅ **Done** (2026-12-17)

## ⏳ Phase 4 — Core macOS-Inspired Interface

- [x] PICXY Menu Bar — **first generation shipped in Phase 3** (menu, clock, launcher + search)
- [ ] Menu Bar: dynamic active-application menus, global menu integration
- [ ] PICXY Dock (magnification, indicators, auto-hide)
- [ ] Window decorations (three circular monochrome controls, left side)
- [ ] Launchpad (fullscreen app grid)
- [ ] Spotlight (Meta+Space global search with ranking)

**Deliverable:** Functional first-generation PICXY Desktop — 🔄 in progress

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

## ⏳ Phase 8 — Installer & Recovery

- [x] **Interim path:** `archinstall` + `arch-install-scripts` included in the ISO (install-ready today)
- [x] `documentation/INSTALL.md` — guided + manual install guides
- [ ] Calamares (verified Arch integration) or evaluated alternative
- [ ] Btrfs subvolume layout defaults · optional LUKS2 UX
- [ ] Snapper + pacman hooks snapshots (verified workflow)
- [ ] Recovery documentation and tools

**Deliverable:** Installable operating system — 🔄 in progress (archinstall available now)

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
