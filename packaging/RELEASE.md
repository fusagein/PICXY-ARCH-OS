# 🚀 PICXY ARCH OS 1.0.0 — Stable Release

**The first stable release you can flash, boot, and install on real hardware.**

## ✨ What's inside

- 🐧 **Arch Linux base** — rolling, verified package signatures, multilib enabled
- 🖥️ **Hyprland rice** — warm dark & beige desktop (adapted from [tobiaisu's unixporn 1b7z7ll](https://dotfiles.lol/rices/reddit-1b7z7ll)):
  - 📊 **Waybar** — workspaces · volume · brightness · battery · **CPU temperature (capped at 70 °C)** · layout · clock
  - 🚀 **Fuzzel** app launcher · **foot** terminal (Liberation Mono) · **hyprpaper** wallpaper
  - 🌫️ Rounded corners, layer blur, warm beige borders, smooth rice animations
- 🧭 **PICXY Installer** — minimal Qt6 GUI (or fully scripted `--batch` CLI) → silent `archinstall`
- 🌡️ **Hardware health** — `ryzenadj` locks CPU Tctl at **70 °C**, **NBFC** fan control, `lm_sensors` + `picxy-temp` sensor readout, thermal services enabled at boot
- 🔐 **SDDM** with automatic login straight into the Hyprland desktop
- 💿 **Bootable ISO** — BIOS (syslinux) + UEFI (systemd-boot), `linux` and `linux-lts` entries
- 🎮 **AMD graphics stack** — AMDGPU, Mesa, RADV, 32-bit libs ready for Steam/Proton
- 🌐 **NetworkManager + Bluetooth (BlueZ) + PipeWire audio**
- 🔧 **Debug SSH** on the live medium (user `root`, password `picxy`) for automation
- 🔬 **Verified by CI on every push** — real `mkarchiso` build → QEMU boot → desktop smoke test (login, session marker, painted screenshot) → **real install onto a blank disk** + verification

## 📦 Files

| File | Purpose |
|---|---|
| 📀 `picxy-arch-os-*.iso` | The installable ISO (write to USB) |
| 🔏 `*.iso.sha256` | Checksum — verify before flashing |
| 📋 `MANIFEST.txt` | Build metadata |
| 🖼️ `picxy-desktop-screenshot.png` | Desktop smoke-test screenshot |

## 🖥️ Target hardware

- **HP EliteBook 845 G8** — Ryzen 5 PRO 5655U · Radeon iGPU · 16 GB · 512 GB NVMe
- Works on most x86_64 UEFI laptops; hardware checklist lives in `documentation/INSTALL.md`

## 🧭 Install

```bash
# boot the ISO → desktop appears → double-click "PICXY Installer", or from a terminal:
picxy-installer --batch --disk /dev/vda --user picxy --password picxy123 --hostname picxy
```

Full guide: [`documentation/INSTALL.md`](https://github.com/fusagein/PICXY-ARCH-OS/blob/main/documentation/INSTALL.md)

## 📌 Notes

- ⬜ Physical HP EliteBook 845 G8 validation checklist not yet executed on the real device — **report results if you test!**
- ❌ No promise for anti-cheat games or proprietary creative suites

---
> 🖤 PICXY ARCH OS — *Premium. Minimalist. Monochrome. Real.*
