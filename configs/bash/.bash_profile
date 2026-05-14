# Bash Profile for ThinkPad X1 Carbon
# Auto-start niri on tty1 login

# Source .bashrc if it exists
if [ -f ~/.bashrc ]; then
    . ~/.bashrc
fi

# Source proxy configuration (environment.d not read by login shell)
if [ -f ~/.config/environment.d/25-proxy.conf ]; then
    set -a
    source ~/.config/environment.d/25-proxy.conf
    set +a
fi

# Setup Wayland environment
export XDG_RUNTIME_DIR="/run/user/$(id -u)"
export XDG_SESSION_TYPE=wayland
export XDG_CURRENT_DESKTOP=niri
export MOZ_ENABLE_WAYLAND=1

# Auto-start niri on tty1
if [[ -z "$WAYLAND_DISPLAY" && "$(tty)" == "/dev/tty1" ]]; then
    # -l prevents the login shell loop
    exec niri-session -l
fi
