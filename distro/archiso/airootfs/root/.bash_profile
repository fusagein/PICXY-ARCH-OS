# 🖤 PICXY live session — start Hyprland on tty1 (SSH/serial untouched)
if [ "$(tty 2>/dev/null)" = "/dev/tty1" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
    echo "PICXY_LOGIN_OK" > /dev/ttyS0 2>/dev/null || true
    exec /usr/bin/picxy-hyprland
fi
