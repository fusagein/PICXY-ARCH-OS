# 📱 applications/ — PICXY Application Suite

**Responsibility:** First-party applications shipped with PICXY OS.

| App | Purpose |
|---|---|
| `welcome/` | First-boot welcome & guided setup |
| `settings/` | System Settings (macOS-organized, changes real config) |
| `store/` | Software marketplace: pacman · Flathub · labeled AUR |
| `gaming-hub/` | Steam/Proton/Heroic/Lutris management, overlays, FPS |
| `system-monitor/` | CPU/GPU/RAM/VRAM/disk/network with memory-pressure view |
| `recovery/` | Snapshot browser, restore guidance, repair actions |

## 📜 Rules

- ✅ Qt 6 + QML · consume design tokens · RTL-ready
- ✅ Store labels sources clearly (official / PICXY / Flatpak / community AUR)
- ✅ Privileged actions go through polkit — never embedded root
- 🚫 Never disable signature verification to make install work

**Status:** ⬜ Phase 6 (Welcome/Store/Update) · Phase 7 (Gaming Hub)
