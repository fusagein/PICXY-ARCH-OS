# 📦 packaging/ — Repositories & Releases

**Responsibility:** Turning built artifacts into distributable PICXY packages and releases.

| Item | Purpose |
|---|---|
| `pacman-repo/` | PICXY custom repository (db, package pool, signing policy) |
| `flatpak/` | Flatpak packaging refs for PICXY apps |
| `release/` | Release manifest template, checksums, changelog generation |

## 📜 Rules

- ✅ Upstream Arch packages stay upstream — PICXY repo only adds PICXY packages
- ✅ Checksums + manifest generated for every release artifact
- ✅ Known-good artifacts are archived, never silently overwritten
- ❌ No private signing keys committed — ever

**Status:** ⬜ Phase 10 (release engineering)
