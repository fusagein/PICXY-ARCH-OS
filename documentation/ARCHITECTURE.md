# 🏗️ PICXY ARCH OS — Technical Architecture

> Source of truth for how the system is put together. Update this document whenever the architecture changes.

## 1️⃣ Foundation

| Concern | Choice | Notes |
|---|---|---|
| 🐧 Distro base | Arch Linux (rolling) | official repos only as upstream |
| 📦 ISO tool | Archiso | independent PICXY profile, host config untouched |
| ⚙️ Init | systemd | never forked |
| 📦 Packages | pacman | system package manager of record; Flatpak + optional AUR on top |
| ⏱️ Kernels | `linux` (default) + `linux-lts` (fallback boot entry) | AMD microcode via `linux-firmware` / `amd-ucode` |
| 🔁 Boot | UEFI · systemd-boot (documented fallback) | PICXY branded boot entries |

## 2️⃣ Graphics & Display

```text
Application → OpenGL / Vulkan (RADV)
                 ↓
              Mesa (AMDGPU)
                 ↓
        KWin (Wayland compositor)
                 ↓
            kernel AMDGPU
```

- ✅ In-kernel **AMDGPU** only — **no NVIDIA**, no unverified kernel patches
- ✅ Hardware acceleration: VA-API, 32-bit `lib32-mesa` for Steam/Proton
- ✅ Verified against Ryzen 5 PRO 5655U integrated graphics before any claim

## 3️⃣ PICXY Desktop Shell

The shell is an **independent layer on top of KWin** — Plasma Shell is *not* the primary interface.

| Component | Tech | Responsibility |
|---|---|---|
| 📋 Menu Bar | Qt6/QML + D-Bus | global menus, status area, clock |
| 🚀 Dock | Qt6/QML | app launching, magnification, indicators |
| 🪟 Decorations | KWin scripts/theme | three circular monochrome controls |
| 🔍 Spotlight | Qt6 + search service | global search index |
| 🗂️ Finder | Qt6 + KIO | file management, Quick Look |
| 🪟 Mission Control | KWin IPC | windows/spaces overview |
| 🎛️ Control Center | Qt6/QML | real system toggles (NetworkManager, PipeWire, UPower) |
| 🔔 Notifications | org.freedesktop.Notifications | single notification daemon |

**Rules:**
- 🔌 KDE Frameworks reused as *backend* (KIO, KGlobalAccel, D-Bus menus) — never as the visible desktop
- 🚫 No second compositor, no fake toggles, no invented APIs
- 🧩 Shared menu API for PICXY apps; proper fallback for apps without global-menu support

## 4️⃣ Session Infrastructure

```text
SDDM → picxy-session (Wayland)
         ├── kwin_wayland
         ├── picxy-shell (menu bar, dock, decorations)
         ├── picxy-session-service (D-Bus, settings sync)
         ├── NetworkManager / BlueZ / PipeWire / WirePlumber
         ├── UPower · power-profiles-daemon · systemd-logind
         └── xdg-desktop-portal (file pickers, screenshare)
```

## 5️⃣ Data & Storage

| Item | Choice |
|---|---|
| 💾 Default FS | **Btrfs** (separate `@`, `@home`, `@log`, `@cache` subvolumes) |
| 🔄 Alt FS | ext4 |
| 🔐 Encryption | optional **LUKS2** with clearly explained recovery key |
| 🧊 Snapshots | Snapper + pacman hooks (verified before claiming rollback) |
| 🪪 Trim | `fstrim.timer` (Btrfs: proper discard policy) |

## 6️⃣ Power Management

Three modes via **one** coherent stack (`power-profiles-daemon` + UPower + tuned settings):

| Mode | Behavior |
|---|---|
| ⚡ Performance | max CPU boost, safe thermals, gaming |
| ⚖️ Balanced | default — performance vs battery |
| 🔋 Battery Saver | fewer background jobs, reduced effects, dimmer |

- 🚫 Never bypass firmware thermal protection
- 🚫 No competing power daemons (TLP + auto-cpufreq + PPD conflicts avoided)

## 7️⃣ Memory (16 GB target)

- 🌀 **zram** (zram-generator) + modest swap file fallback
- 📊 memory-pressure monitoring in System Monitor
- 🚫 no excessive iGPU RAM reservation, no unbenchmarked "boost" claims

## 8️⃣ Security Model

- ✅ pacman signature verification always on
- ✅ polkit for every privileged operation; UI never holds root
- ✅ structured process spawning — no `sh -c` string concatenation with user input
- ✅ AUR clearly labeled community-maintained; no silent script execution
- ✅ firewall (nftables/ufw choice made in Phase 2) with secure defaults
- 🔐 Secure Boot: only with documented signing workflow — otherwise explicitly "not configured"

## 9️⃣ Repository Module Map

| Module | Build | Depends on |
|---|---|---|
| `distro/` | Archiso → ISO | all package lists |
| `desktop/` | CMake (C++/QML) | Qt6, KF6, KWin |
| `services/` | CMake + Rust crates | systemd, D-Bus |
| `applications/` | CMake (Qt6) | services APIs |
| `installer/` | Calamares modules | distro/ |
| `branding/` | assets only | — |
| `packaging/` | repo scripts | distro/ |

## 🔟 Anti-Goals

- 🚫 New Wayland compositor (initial project)
- 🚫 Forked kernel/systemd/pacman/mesa/KWin
- 🚫 Colorful theming, Apple assets, proprietary fonts
- 🚫 Claiming compatibility, builds, or performance numbers that were not measured
