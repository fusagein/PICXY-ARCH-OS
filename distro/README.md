# 💿 distro/ — Archiso & Base System

**Responsibility:** Everything that produces the bootable PICXY OS image.

| Path | Purpose |
|---|---|
| `archiso/` | Independent Archiso profile (`profiledef.sh`, `airootfs/`, boot entries) |
| `packages/` | Package lists: base, graphics, desktop, gaming, creator |
| `configuration/` | Base system config (pacman, mkinitcpio, systemd, network) |
| `boot/` | systemd-boot entries, kernel params, SPLASH/branding |
| `live-environment/` | Live session defaults, autologin, welcome state |

## 📜 Rules

- ✅ Host Arch configuration is **never** modified to build the ISO
- ✅ Modular: upstream packages ≠ PICXY config ≠ PICXY shell ≠ branding
- ✅ `linux` default + `linux-lts` fallback + `amd-ucode`
- 🚫 No kernel/systemd/pacman forks

**Status:** ⬜ Phase 2 — First bootable ISO
