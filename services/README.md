# ⚙️ services/ — PICXY System Services

**Responsibility:** Background daemons that connect the UI to the real operating system.

| Service | Language | Purpose |
|---|---|---|
| `session-service/` | C++/Rust | Session D-Bus hub, shell state, settings sync |
| `power-service/` | Rust | Power modes (Performance / Balanced / Saver), UPower integration |
| `hardware-service/` | Rust | Hardware detection, thermals, sensors, LED/backlight |
| `update-service/` | Rust | pacman + Flatpak update orchestration, history, snapshots |
| `search-service/` | Rust | Spotlight indexing (respecting privacy exclusions) |

## 📜 Rules

- ✅ Secure IPC over D-Bus with polkit checks — UI never runs privileged
- ✅ One coherent strategy per domain (no competing power daemons)
- ✅ Structured process spawning — never string-concatenated shell commands
- 🚫 No telemetry, no hidden background churn

**Status:** ⬜ Phase 6
