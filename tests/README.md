# 🧪 tests/ — Test Suite

**Responsibility:** Automated verification that runs on GitHub Actions runners.

| File | Purpose |
|---|---|
| `run-tests.sh` | Master runner: syntax, exec bits, structure, README gates, security gate |

## 🔗 Related workflows

- ⚡ `.github/workflows/ci.yml` — runs this suite on every push
- 💿 `iso-build.yml` — real ISO builds (Phase 2)

## 📈 Future suites

- `unit/` — C++/Rust unit tests (Phase 6)
- `integration/` — D-Bus & service contracts (Phase 6)
- `vm/` — QEMU boot/install scripts (Phase 9)

**Status:** ✅ Foundation suite active
