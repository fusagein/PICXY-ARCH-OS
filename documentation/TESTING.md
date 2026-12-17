# 🧪 PICXY ARCH OS — Testing Strategy

> Testing happens at four levels. Nothing is claimed as compatible until the matching level passes.

## 1️⃣ Unit Tests

| Target | Tooling |
|---|---|
| 🔧 Core libraries & helpers | C++: CTest/GoogleTest · Rust: `cargo test` |
| ⚙️ Settings & config parsing | fixtures + golden files |
| 📦 Package transaction logic | mocked pacman/libalpm interfaces |

**Runner:** GitHub Actions (`ci.yml`) on every push.

## 2️⃣ Integration Tests

| Area | Verified over |
|---|---|
| 🖥️ Desktop session startup | D-Bus session bus |
| 🔔 Notifications | `org.freedesktop.Notifications` contract tests |
| 🌐 Network / Bluetooth | NetworkManager + BlueZ test fixtures |
| 📦 Package & update flows | containerized pacman sandbox |

## 3️⃣ Virtual Machine Tests

| Stage | Checks |
|---|---|
| 💿 ISO boot | UEFI firmware boot, systemd-boot menu, splash |
| 🖥️ Live session | PICXY shell starts, apps launch |
| 🧭 Installer | partitioning preview, Btrfs, user creation |
| 🔁 Installed boot | reboot from virtual disk, login |
| 🆘 Recovery | snapshot restore procedure |

**Environments:** QEMU (CI-friendly) and VMware (manual matrix).

> ⚠️ VM tests do **not** validate battery, thermals, GPU performance, touchpad, or Wi-Fi.

## 4️⃣ Physical Laptop Tests — HP EliteBook 845 G8

| Category | Cases |
|---|---|
| 🎮 Graphics | OpenGL, Vulkan (RADV), VA-API decode, external display |
| 📶 Connectivity | Wi-Fi, Bluetooth, USB-C data/DP |
| 🔊 Audio | speakers, mic, headset jack, PipeWire routing |
| 🖱️ Input | keyboard, touchpad taps, 3/4-finger gestures |
| 🔋 Power | battery curves, 3 power profiles, suspend/resume, lid close |
| 🌡️ Thermals | fan behavior under load, no thermal throttling anomalies |
| 🎮 Gaming | Steam/Proton titles, MangoHud overlay, FPS stability |

## 📋 Status Vocabulary (used in every report)

| Label | Meaning |
|---|---|
| ✅ Tested successfully | executed end-to-end, result recorded |
| 🟡 Partially implemented | works in limited scope |
| ⬜ Not yet implemented | not started |
| ❌ Failed | executed, broke — issue opened |
| 🔶 Not yet tested | implemented, not verified |

## 🚫 Honesty Rules

- ❌ No performance numbers without a recorded benchmark
- ❌ No hardware compatibility claims without physical testing
- ❌ No "build succeeded" without a real build log
- ❌ No rollback claims without a tested snapshot restore
