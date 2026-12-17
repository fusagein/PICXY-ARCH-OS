# 🖥️ desktop/ — PICXY Desktop Shell

**Responsibility:** The custom macOS-inspired desktop experience running on KWin/Wayland.

| Module | Purpose |
|---|---|
| `picxy-shell/` | Shell root: QML entry, shared Qt Quick controls, design-token import |
| `menu-bar/` | Top global menu bar + shared menu API + status area |
| `dock/` | Floating dock: magnification, indicators, auto-hide, stacks |
| `finder/` | File manager (icon/list/column/gallery, tabs, Quick Look) |
| `launcher/` | Launchpad fullscreen app grid |
| `spotlight/` | Meta+Space global search UI |
| `mission-control/` | Windows/spaces overview via KWin IPC |
| `control-center/` | Real system toggles (NetworkManager, PipeWire, UPower) |
| `notification-center/` | Notification history, grouping, widgets |
| `window-decorations/` | Three circular monochrome controls, rounded corners |
| `lock-screen/` | Secure lock screen on PAM/logind infrastructure |

## 📜 Rules

- ✅ Qt 6 / QML / C++ · KWin stays the compositor
- ✅ KDE Frameworks as **backend only** — Plasma Shell is not the interface
- ✅ Monochrome design tokens from `documentation/DESIGN-TOKENS.md`
- 🚫 No fake toggles, no decorative-only features

**Status:** ⬜ Phases 3–5
