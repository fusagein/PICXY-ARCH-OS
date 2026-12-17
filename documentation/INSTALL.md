# 🧭 PICXY ARCH OS — Installation Guide (Alpha)

> Two supported installation paths on the HP EliteBook 845 G8 (or any x86_64 UEFI laptop).

## 1️⃣ Before you start

- 🔌 Plug in the charger (installation on battery is a bad idea)
- 💾 Flash the ISO to a USB stick (`dd`, Ventoy, or Rufus in DD mode)
- 🔐 Back up anything important on the target disk — **installation erases the chosen disk**
- 📶 Have Wi-Fi available for package downloads (wired is more reliable)

## 2️⃣ Path A — Guided install with `archinstall` (recommended)

1. 🖥️ Boot the PICXY ISO (BIOS menu or UEFI entry)
2. 🔑 Login: `root` (empty password) → the PICXY desktop starts automatically
3. 📟 Open a terminal (`foot` is installed) and run:
   ```bash
   archinstall
   ```
   *(if `foot` is not running: switch to tty2 with `Ctrl+Alt+F2` and login as `root`)*
4. 🧭 In archinstall choose:
   - **Filesystem:** `btrfs` (recommended) or `ext4`
   - **Bootloader:** `systemd-boot`
   - **Profile:** `Desktop` → pick any minimal one, **or** `Minimal` and set the user shell
   - **Disk:** select the internal Samsung NVMe explicitly
   - **Encryption:** optional LUKS — **write down the recovery key**
5. 🚀 Let it finish, then `reboot`, remove the USB, and log in

## 3️⃣ Path B — Manual install (full control)

```bash
# 1. Partition (example: whole disk, UEFI)
gdisk /dev/nvme0n1        # → n:1 EFI (512M, type EF00), n:2 Linux (rest, type 8300)

# 2. Format
mkfs.fat -F32 /dev/nvme0n1p1
mkfs.btrfs /dev/nvme0n1p2 # or mkfs.ext4

# 3. Btrfs subvolumes
mount /dev/nvme0n1p2 /mnt
btrfs subvolume create /mnt/@
btrfs subvolume create /mnt/@home
btrfs subvolume create /mnt/@log
btrfs subvolume create /mnt/@cache
umount /mnt
mount -o compress=zstd,subvol=@ /dev/nvme0n1p2 /mnt
mkdir -p /mnt/{home,boot,log,cache}
mount -o compress=zstd,subvol=@home /dev/nvme0n1p2 /mnt/home
mount /dev/nvme0n1p1 /mnt/boot

# 4. Install base
pacstrap -K /mnt base linux linux-firmware amd-ucode nano networkmanager \
    sddm kwin qt6-declarative qt6-wayland layer-shell-qt swaybg xorg-server \
    pipewire pipewire-pulse wireplumber bluez arch-install-scripts

# 5. Fstab & chroot
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt

# 6. System config
ln -sf /usr/share/zoneinfo/Asia/Tehran /etc/localtime
hwclock --systohc
echo "picxy" > /etc/hostname
echo "en_US.UTF-8 UTF-8" > /etc/locale.gen && locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# 7. User + bootloader
useradd -m -G wheel -s /bin/bash picxy && passwd picxy
bootctl install
echo "default picxy.conf" > /boot/loader/loader.conf
# (kernel entries are auto-detected by bootctl; add fallback= if desired)

# 8. Enable services
systemctl enable NetworkManager sddm bluetooth

# 9. Apply PICXY desktop (from the live session files)
mkdir -p /etc/skel/.config
cp /usr/share/wayland-sessions/picxy.desktop /usr/share/wayland-sessions/ 2>/dev/null || true
# (run these from the LIVE system before reboot, or copy the files over)
```

## 4️⃣ Apply the PICXY desktop to the installed system

From the **live session**, before reboot (or via USB mount afterwards):

```bash
# session + menu bar + wallpaper + defaults
cp /usr/bin/picxy-session   /mnt/usr/bin/
cp /usr/bin/picxy-menubar   /mnt/usr/bin/
cp /usr/share/wayland-sessions/picxy.desktop /mnt/usr/share/wayland-sessions/
mkdir -p /mnt/etc/skel/.config /mnt/root/.config
cp /root/.config/kwinrc /mnt/etc/skel/.config/kwinrc
cp /root/.config/kwinrc /mnt/root/.config/kwinrc
mkdir -p /mnt/usr/share/backgrounds
cp -r /usr/share/backgrounds/picxy /mnt/usr/share/backgrounds/
```

Then in `arch-chroot /mnt`:

```bash
systemctl enable sddm NetworkManager
# optional: autologin your user (edit /etc/sddm.conf.d/00-picxy.conf)
```

## 5️⃣ Post-install checklist (physical laptop)

| # | Check | Status vocabulary |
|---|---|---|
| 1 | 🎮 OpenGL + Vulkan (RADV) | ✅ / ❌ |
| 2 | 📶 Wi-Fi + Bluetooth | ✅ / ❌ |
| 3 | 🔊 Audio (PipeWire) + mic | ✅ / ❌ |
| 4 | 🖱️ Touchpad, taps, gestures | ✅ / ❌ |
| 5 | 🔋 Battery + 3 power profiles | ✅ / ❌ |
| 6 | 😴 Suspend / resume | ✅ / ❌ |
| 7 | 🖥️ External display via USB-C | ✅ / ❌ |
| 8 | 🎮 Steam / Proton smoke test | ✅ / ❌ |

> ⚠️ Never claim hardware compatibility until this checklist is run on the real device.

## 6️⃣ Recovery

- 🧊 Btrfs snapshots: `snapper -a root create --description pre-update` (Phase 8 tooling)
- 🛠️ Boot the ISO again → `arch-chroot /mnt` for repairs
- 🔐 LUKS: recovery key printed during installation — store it offline
