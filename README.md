# 🖥️ PICXY ARCH OS

> **An original Arch Linux-based personal desktop operating system.**
> Hyprland rice (warm dark & beige) · strict monochrome app identity · engineered for the HP EliteBook 845 G8.

![Base]()
![Desktop]()
![Display]()
![Status]()

---

## 🎯 Mission

PICXY ARCH OS is a **real, installable Linux distribution** — not a theme, not a Plasma skin, not a collection of mockups.
It ships its own bootable ISO, graphical installer, custom desktop shell, application suite, gaming and creator
tooling, update system, and recovery story — while keeping Arch Linux reliability underneath.

## 💻 Target Hardware

| Component | Specification |
|---|---|
| 💻 Laptop | HP EliteBook 845 G8 |
| 🧠 CPU | AMD Ryzen 5 PRO 5655U |
| 🎮 GPU | AMD Radeon Graphics (integrated) — AMDGPU · Mesa · RADV |
| 🧩 RAM | 16 GB DDR4-3200 |
| 💾 Storage | 512 GB Samsung NVMe SSD |
| 🏗️ Architecture | x86_64 · UEFI |

> 🔬 Hardware compatibility is only claimed after real testing on the physical device.

## 🏗️ System Architecture

| Layer | Technology |
|---|---|
| 🐧 Base system | Arch Linux · systemd · pacman · mkinitcpio · UEFI · linux + linux-lts |
| 🖥️ Display | Wayland · **Hyprland** compositor · AMDGPU · Mesa · RADV · VA-API |
| 🧱 Desktop shell | **Hyprland rice** — Waybar (CPU temp) · Fuzzel · foot · hyprpaper · Qt 6 installer |
| 🔊 Media | PipeWire · WirePlumber |
| 🌐 Connectivity | NetworkManager · BlueZ · libinput |
| 📦 Packages | pacman (system of record) · Flatpak · optional AUR |
| 💿 ISO & install | Archiso profile · **PICXY Installer** (one-click GUI around archinstall) |
| 🔒 Security | verified signatures · polkit · least privilege · firewall · optional LUKS2 |

## 🎨 Design Identity

### 🎨 Strict Monochrome Palette

| Element | Color |
|---|---|
| 🌑 Main background | `#080808` |
| ⬛ Secondary background | `#151515` |
| 🪟 Cards & panels | `#1B1B1B` |
| 📦 Inner surfaces | `#202020` |
| 📝 Primary text | `#F5F5F5` |
| 📄 Secondary text | `#E0E0E0` |
| ✨ Accent | `#FFFFFF` |

> ❌ No blue / purple / pink accents · no colorful gradients · no proprietary Apple assets or fonts.

### 🔤 Typography

- **Primary font:** Inter — with a complete fallback chain
- 🌐 Persian & Arabic support · correct RTL layout · consistent hierarchy

## 📂 Repository Structure

```text
PICXY-ARCH-OS/
├── distro/            # 💿 Archiso profile, packages, base configuration, boot
├── desktop/           # 🖥️ Hyprland rice configs + PICXY GUI installer
├── services/          # ⚙️ session, power, hardware, update, search services
├── applications/      # 📱 settings, store, gaming hub, monitor, welcome, recovery
├── installer/         # 🧭 Calamares / installer integration
├── branding/          # 🎨 logos, wallpapers, boot splash, icons
├── packaging/         # 📦 repo & release packaging
├── tests/             # 🧪 unit, integration, structure tests
├── scripts/           # 🔧 build, validation, release scripts
├── documentation/     # 📚 architecture, roadmap, design tokens, testing
└── .github/workflows/ # ⚡ CI + ISO builds on GitHub Actions runners
```

## 🗺️ Development Roadmap

| Phase | Milestone | Status |
|---|---|---|
| 1 | 🧱 Project foundation | ✅ Done |
| 2 | 💿 First bootable Alpha ISO | ✅ Done |
| 3 | 🖥️ Base desktop session (Hyprland/Wayland) | ✅ Done |
| 4 | 🧩 Hyprland rice (Waybar · Fuzzel · foot · temp bar) | ✅ Done |
| 5 | 🪟 Advanced desktop (launcher, lock screen, …) | ⬜ Pending |
| 6 | 📱 System application suite | ⬜ Pending |
| 7 | 🎮 Gaming & creator environment | ⬜ Pending |
| 8 | 🧭 Installer & recovery | 🔄 In progress (GUI + real-install CI test) |
| 9 | 🧪 Complete testing campaign | ⬜ Pending |
| 10 | 🚀 PICXY OS 1.0 stable release | ⬜ Pending |

See [documentation/ROADMAP.md](documentation/ROADMAP.md) for full details.

## 🚀 Building

All builds run on **GitHub Actions runners** — this workspace only sends commands.

| Workflow | Purpose | Trigger |
|---|---|---|
| ⚡ `ci.yml` | Structure validation · shell syntax checks · test suite · desktop compile | every push |
| 💿 `iso-build.yml` | Archiso ISO generation + checksums + **QEMU boot + desktop smoke test** | pushes touching `distro/**`, `desktop/**` |
| 🚀 `iso-build.yml` (release) | Builds, verifies, then **publishes a GitHub Release with the ISO** | pushing a `v*` tag |

## 📥 Download

Grab the latest installable ISO from
**[Releases](https://github.com/fusagein/PICXY-ARCH-OS/releases)** —
flash it, boot it, click **Install PICXY** in the bar (one-click GUI, no commands).
Full guide in [`documentation/INSTALL.md`](documentation/INSTALL.md).

## 📸 Screenshots

> 🔄 Auto-updated by CI from the latest verified QEMU build.

![PICXY Desktop — latest verified build](documentation/screenshots/latest-desktop.png)

*🖥️ PICXY Desktop: Hyprland rice — warm dark wallpaper, Waybar with CPU temperature, captured from the real ISO in QEMU.*

## 🧪 Testing Strategy

1. 🧪 **Unit tests** — core libraries, helpers, config parsing
2. 🔗 **Integration tests** — session, D-Bus, services, package transactions
3. 📀 **VM tests** — UEFI boot, live session, installer, recovery (QEMU/VMware)
4. 💻 **Physical tests** — GPU, Wi-Fi, audio, touchpad, gestures, battery, thermals

> ⚠️ VM testing never proves physical hardware compatibility.

## 🛡️ Security Principles

- ✅ Verified package signatures — never disabled
- ✅ Least privilege · polkit · isolated users
- ✅ No embedded credentials or private keys
- ✅ No unverified script execution
- ✅ Secure Boot only with a documented, real signing process

## ⚙️ Engineering Rules

- 🔍 Inspect before modifying · verify current official docs before implementing
- 📈 Incremental verification — never claim a build that did not run
- 🧩 Modular, maintainable, production-quality code
- 📝 Documented limitations · honest reporting of partial results

---

### 🔗 Links

- 📦 Repository: [github.com/fusagein/PICXY-ARCH-OS](https://github.com/fusagein/PICXY-ARCH-OS)
- 📚 Arch Wiki: [wiki.archlinux.org](https://wiki.archlinux.org)
- 🛠️ Archiso: [wiki.archlinux.org/title/Archiso](https://wiki.archlinux.org/title/Archiso)

> 🖤 PICXY ARCH OS — *Premium. Minimalist. Monochrome. Real.*
