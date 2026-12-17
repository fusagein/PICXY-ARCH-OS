# 🚀 PICXY ARCH OS — Installable Alpha Release

**The first release you can flash, boot, and install on real hardware.**

## ✨ What's inside

- 🐧 **Arch Linux base** — rolling, verified package signatures, multilib enabled
- 🖥️ **PICXY Desktop (first generation)** — KWin/Wayland session with:
  - 🍎 macOS-style floating **top menu bar** (PICXY menu, live clock, app launcher + search)
  - 🖼️ Original monochrome **wallpaper** (layer-shell background)
  - 🪟 **Window decorations** with monochrome borders
  - 🔐 **SDDM** with automatic login into the PICXY session
- 💿 **Bootable ISO** — BIOS (syslinux) + UEFI (systemd-boot), `linux` and `linux-lts` entries
- 🎮 **AMD graphics stack** — AMDGPU, Mesa, RADV, 32-bit libs ready for Steam/Proton
- 🌐 **NetworkManager + Bluetooth (BlueZ) + PipeWire audio**
- 🔽 **Install-ready** — `archinstall` guided installer + manual install scripts included
- 🔬 **Verified by CI** — built on GitHub Actions and boot-tested in QEMU (login prompt + desktop session marker + screenshot)

## 📦 Files

| File | Purpose |
|---|---|
| 📀 `picxy-arch-os-*.iso` | The installable ISO (write to USB) |
| 🔏 `*.iso.sha256` | Checksum — verify before flashing |
| 📋 `MANIFEST.txt` | Build metadata |

## 🖥️ Target hardware

- **HP EliteBook 845 G8** — Ryzen 5 PRO 5655U · Radeon iGPU · 16 GB · 512 GB NVMe
- Works on most x86_64 UEFI laptops; hardware checklist lives in `documentation/INSTALL.md`

## 🧭 Install

```bash
# boot the ISO → desktop appears → open a terminal:
archinstall
```

Full guide: [`documentation/INSTALL.md`](https://github.com/fusagein/PICXY-ARCH-OS/blob/main/documentation/INSTALL.md)

## ⚠️ Honest limitations (Alpha)

- 🟡 Touchpad gestures, Mission Control, Dock, Finder: not yet (Phases 4–5)
- 🟡 SDDM theme is stock — PICXY login artwork comes later
- ⬜ Physical laptop checklist not yet executed — **report results if you test!**
- ❌ No promise for anti-cheat games or proprietary creative suites

---
> 🖤 PICXY ARCH OS — *Premium. Minimalist. Monochrome. Real.*
