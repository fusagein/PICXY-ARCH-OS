# 🧭 installer/ — PICXY Installer

**Responsibility:** Graphical installation experience.

- 🥇 **Preferred:** Calamares — *only with a verified, maintained Arch integration*
- 🥈 Fallback: evaluated alternative — **never** a from-scratch partitioner

## 📋 Required capabilities

PICXY branding · language · keyboard · timezone · network status
· automatic **and** manual partitioning · Btrfs / ext4 · optional LUKS2
· user creation · bootloader setup · progress + logs + error reporting
· post-install validation

## 🛡️ Safety rules

- ❌ Never format a disk without explicit user confirmation
- ❌ Never auto-select a physical disk
- ❌ Development/VM runs must **never** touch a host physical disk
- ✅ Always show target device, capacity, and destructive consequences

**Status:** ⬜ Phase 8
