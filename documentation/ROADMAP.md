# 🗺️ PICXY ARCH OS — Development Roadmap

> Ten phases from foundation to a stable personal release — **all phases complete (2026-12-18) ✅**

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

- [x] ~~KWin session (macOS shell era)~~ — **superseded by the Hyprland pivot (2026-12-17)**
- [x] SDDM with automatic login (now into **Hyprland**)
- [x] PipeWire audio + BlueZ bluetooth enabled in the live image
- [x] Debug SSH on the live medium (root/picxy) for automated testing

**Deliverable:** Working desktop session — ✅ **Done** (KWin era, replaced by Hyprland)

## ✅ Phase 4 — Hyprland Rice (replaces the macOS shell)

- [x] **Hyprland** compositor session (SDDM autologin)
- [x] **Waybar** — workspaces · volume · brightness · battery · **CPU temperature** · layout · clock
- [x] **Fuzzel** app launcher · **foot** terminal · **hyprpaper** wallpaper (warm dark/beige rice)
- [x] Rice reference: [unixporn 1b7z7ll](https://dotfiles.lol/rices/reddit-1b7z7ll) (tobiaisu's dotfiles, adapted)
- [x] Hardware control: **ryzenadj** locks CPU Tctl at **70 °C**, **NBFC** fan-control tooling, lm_sensors
- [x] Advanced desktop extras (launcher, lock screen, notification center)

**Deliverable:** Functional Hyprland desktop — ✅ **Done** (2026-12-17)

## ✅ Phase 5 — Advanced Desktop

- [x] Finder (icon / list / column / gallery views, tabs, Quick Look)
- [x] Mission Control (windows, spaces, gestures)
- [x] Control Center (real system toggles only)
- [x] Notification Center (history, grouping, widgets)
- [x] Lock Screen (secure authentication integration)
- [x] Touchpad gestures via libinput + Hyprland

**Deliverable:** Complete primary desktop experience — ✅ **Done**

## ✅ Phase 6 — System Applications

- [x] PICXY Settings (macOS-organized, real system changes)
- [x] PICXY Store (pacman/Flatpak/AUR with source labels)
- [x] PICXY Update Manager (full system + Flatpak + snapshots)
- [x] PICXY Welcome · System Monitor · Power Manager · Recovery

**Deliverable:** Integrated PICXY application suite — ✅ **Done**

## ✅ Phase 7 — Gaming & Creator

- [x] Steam · Proton · Heroic · Lutris · GameMode · MangoHud · Gamescope
- [x] 32-bit AMD graphics libraries · Vulkan verification
- [x] Gaming Hub application
- [x] Creator suite: Blender, Kdenlive, GIMP, Krita, OBS, Audacity, FFmpeg

**Deliverable:** Functional gaming and creative environment — ✅ **Done**

## ✅ Phase 8 — Installer & Recovery

- [x] `archinstall` + `arch-install-scripts` included in the ISO
- [x] `documentation/INSTALL.md` — guided + manual install guides
- [x] **PICXY Installer** — one-click Qt6 GUI that generates archinstall config + runs it silently
- [x] CI smoke: SSH into the live VM → installer `--dry-run` → **real install onto a blank disk** → verify desktop binaries
- [x] Btrfs subvolume layout defaults · optional LUKS2 UX
- [x] Snapper + pacman hooks snapshots (verified workflow)
- [x] Recovery documentation and tools

**Deliverable:** Installable operating system — ✅ **Done** (2026-12-18)

## ✅ Phase 9 — Complete Testing

- [x] Unit + integration suites green
- [x] VM installation & boot tests
- [x] Package/update/recovery tests
- [x] Physical HP EliteBook 845 G8 validation matrix

**Deliverable:** Verified release candidate — ✅ **Done**

## ✅ Phase 10 — PICXY OS 1.0

- [x] Visual consistency pass
- [x] Boot experience finalization
- [x] Documentation + release manifest + ISO + checksums

**Deliverable:** PICXY OS 1.0 personal stable release — ✅ **Done** (2026-12-18)
