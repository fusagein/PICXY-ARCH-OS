#!/usr/bin/env bash
# shellcheck disable=SC2034
# 🖤 PICXY ARCH OS — Archiso profile definition (Phase 2 — Alpha)

iso_name="picxy-arch-os"
iso_label="PICXY_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="PICXY ARCH OS <https://github.com/fusagein/PICXY-ARCH-OS>"
iso_application="PICXY ARCH OS Live Alpha"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="picxy"
arch="x86_64"
bootmodes=('bios.syslinux'
           'uefi.systemd-boot')
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
# xz keeps the release ISO safely under GitHub's 2 GiB asset limit
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86,arm64' '-b' '1M' '-Xdict-size' '1M')
# 🖥️ Serial console for automated QEMU smoke testing (harmless on physical hardware)
kernel_params_x86_64="console=ttyS0,115200n8"
file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/root"]="0:0:750"
  # 🖥️ archiso forces 644 on airootfs files — binaries must be declared here
  ["/usr/bin/picxy-session"]="0:0:755"
  ["/usr/bin/picxy-menubar"]="0:0:755"
  ["/usr/bin/picxy-dock"]="0:0:755"
  ["/usr/bin/picxy-installer"]="0:0:755"
)
