# Carbon Atomic - Project Context

## Overview

This is a custom Fedora 43 bootc image for ThinkPad X1 Carbon laptops. It uses an immutable/atomic OS design where the entire system is built as a container image and deployed via `bootc`.

## Architecture

- **Containerfile**: Defines the OS image (packages, system configs, services)
- **install.sh**: Sets up user home directory configs via symlinks
- **configs/**: All dotfiles and configurations (symlinked to ~/.config/)
- **scripts/**: Helper scripts for power management, screen recording, etc.
- **systemd/**: User-level systemd services for desktop components

## Key Technologies

- **bootc**: Fedora's container-native OS deployment
- **niri**: Scrollable tiling Wayland compositor
- **Noctalia**: QuickShell-based desktop shell (status bar, launcher, notifications, lock screen, control center, clipboard manager, settings panel)
- **Ghostty**: GPU-accelerated terminal
- **zsh + spaceship**: Shell with prompt theme
- **keyd**: System-level key remapping (CapsLock → Esc/Ctrl)
- **yazi**: Terminal file manager (Mod+E)
- **Fcitx5**: Chinese input method framework
- **swayidle**: Idle management (screen lock, dimming)

## Build Requirements

- Podman or Docker
- Red Hat internal network access (for internal packages)

## bootc Development Toolbox

A toolbox container for bootc development and testing:

```bash
# Build and create toolbox
just toolbox-create

# Enter toolbox
just toolbox-enter
```

**Included tools:**
- bootc build deps (libzstd-devel, ostree-devel, cargo-rpm-macros, etc.)
- bcvk (bootc virtualization kit) for VM testing
- tmt for test framework
- Fedora packaging tools (koji, mock, fedpkg)

See `toolbox/README.md` for detailed usage.

## Testing Changes

```bash
# Build locally
podman build -t localhost/carbon-atomic:latest .

# Test on a VM or spare machine
sudo bootc switch localhost/carbon-atomic:latest
```

## Updating the System

| What changed | Action needed |
|--------------|---------------|
| System packages (Containerfile) | `sudo bootc upgrade && reboot` |
| Existing configs (configs/) | `git pull` in repo - symlinks update automatically |
| New config files/scripts added | Re-run `install.sh` to create new symlinks |
| User-managed apps | Re-run `install.sh` or update individually (see table below) |

Since configs are **symlinked** to the git repo, pulling updates applies them immediately. You only need to re-run `install.sh` when new symlinks need to be created.

## Common Tasks

### Adding a new package
Edit `Containerfile` and add to the appropriate `dnf install` section.

### Adding a new config file
1. Create the config in `configs/<app>/`
2. Update `install.sh` to symlink it
3. Update README.md if it's user-facing

### Adding a new keybinding
Edit `configs/niri/config.kdl` in the `binds` section.

### Adding a new script
1. Create in `scripts/`
2. Make executable: `chmod +x scripts/your-script`
3. It will be auto-symlinked to `~/.local/bin/` by install.sh

### Adding a new systemd user service
1. Create in `systemd/<name>.service`
2. Use `PartOf=graphical-session.target` and `WantedBy=graphical-session.target`
3. Do NOT use `Environment=` - let it inherit from environment.d
4. `install.sh` will symlink and enable it

## User-Managed Apps

Apps installed outside the system image for easier updates:

| App | Type | Location | Update Method |
|-----|------|----------|---------------|
| Obsidian | Flatpak | `md.obsidian.Obsidian` | `flatpak update` |
| Slack | Flatpak | `com.slack.Slack` | `flatpak update` |
| Claude Code | CLI | `~/.claude/` | `claude update` or re-run install.sh |
| Gemini CLI | npm | `~/.npm-global/` | `npm update -g @google/gemini-cli` |

These apps:
- Are installed by `install.sh` on first run
- Can self-update (writable location)
- Avoid `/usr` which is read-only in bootc
- Flatpaks configured for Wayland native via overrides

## Scripts

Helper scripts in `scripts/` (symlinked to `~/.local/bin/`):

| Script | Description | Keybinding |
|--------|-------------|------------|
| `tp-autopower` | Auto power profile (Performance when docked, Power Saver on battery) | - |
| `tp-performance-toggle` | Manual power profile toggle | Mod+P |
| `noctalia-dnd-toggle` | Toggle Do Not Disturb mode | Mod+Shift+N |
| `screen-record-toggle` | Toggle screen recording with wf-recorder | Mod+Shift+R |
| `color-picker` | Pick color from screen (grim + slurp + ImageMagick) | Mod+Shift+C |
| `vpn-select` | VPN selector using fuzzel | Mod+N |
| `secrets-store` | Store/manage secrets in GNOME Keyring | - |
| `load-secrets` | Load secrets from keyring at session start | - |

## Systemd User Services

Services in `systemd/` (symlinked to `~/.config/systemd/user/`):

| Service | Description |
|---------|-------------|
| `noctalia.service` | Desktop shell (status bar, notifications, control center) |
| `swayidle.service` | Idle management (5min lock, 10min screen off, 2min dim warning) |

## File Locations

| Config | Repo Path | System Path |
|--------|-----------|-------------|
| Niri | configs/niri/config.kdl | ~/.config/niri/config.kdl |
| Noctalia | configs/noctalia/ | ~/.config/noctalia/ |
| Ghostty | configs/ghostty/config | ~/.config/ghostty/config |
| ZSH | configs/zsh/.zshrc | ~/.config/zsh/.zshrc |
| Environment | configs/environment.d/*.conf | ~/.config/environment.d/*.conf |
| Vim | configs/vim/vimrc | ~/.config/vim/vimrc |
| Git | configs/git/config | ~/.config/git/config |
| LSD | configs/lsd/*.yaml | ~/.config/lsd/*.yaml |
| Swayidle | configs/swayidle/config | ~/.config/swayidle/config |
| XDG Portal | configs/xdg-desktop-portal/portals.conf | ~/.config/xdg-desktop-portal/portals.conf |
| Fcitx5 | configs/fcitx5/{profile,config} | ~/.config/fcitx5/{profile,config} |
| Bash | configs/bash/.bash_profile | ~/.bash_profile |
| Kerberos | configs/krb5/krb5.conf | /etc/krb5.conf |
| keyd | configs/keyd/default.conf | /etc/keyd/default.conf |
| UDEV | configs/udev/99-thinkpad-pwr.rules | /etc/udev/rules.d/99-thinkpad-pwr.rules |
| Firefox | configs/firefox/policies/policies.json | /usr/lib64/firefox/distribution/policies.json |
| Chromium | configs/chromium/policies/managed/*.json | /etc/chromium/policies/managed/*.json |

## Environment Files

Files in `configs/environment.d/` (processed by systemd at login):

| File | Purpose |
|------|---------|
| `05-path.conf` | User PATH additions (~/.local/bin, ~/.npm-global/bin, etc.) |
| `10-xdg.conf` | XDG Base Directory paths |
| `15-wayland.conf` | Wayland native settings (Fcitx5, VA-API driver, Qt/GTK Wayland) |
| `20-fzf.conf` | FZF configuration (fd backend, preview options) |
| `30-tools.conf` | Tool settings (EDITOR, VIMINIT, Claude Code Vertex config) |

## Session Startup Flow

Understanding how the session starts helps when debugging environment issues:

```
TTY login (console on tty1)
    ↓
PAM authentication → starts systemd --user
    ↓
systemd-environment-d-generator
    → reads ~/.config/environment.d/*.conf
    → sets environment for user manager
    ↓
.bash_profile runs
    → if on tty1 and no WAYLAND_DISPLAY, exec niri-session
    ↓
niri (Wayland compositor) starts
    ↓
niri spawn-at-startup:
    → dbus-update-activation-environment --systemd --all
    → systemctl --user import-environment
    → gnome-keyring-daemon --start --components=secrets,pkcs11
    → load-secrets (fetches from keyring, exports to systemd/dbus)
    → fcitx5 (Chinese input method daemon)
    → systemctl --user start graphical-session.target
    ↓
User services start (noctalia, swayidle)
    → inherit environment from systemd user manager
    → secrets are available via session environment
```

**Key points:**
- TTY login on tty1 triggers `.bash_profile` which starts niri
- `environment.d/*.conf` is processed by systemd before niri starts
- niri imports all environment variables to D-Bus and systemd
- User services inherit the full environment (no `Environment=` overrides)
- Secrets are loaded by `load-secrets` at session start (available to all apps)
- Fcitx5 provides Chinese input across all applications
- `.zshenv` acts as fallback for SSH sessions

## Environment Configuration

To avoid duplication, environment variables and shell settings are split across different files:

| File | Purpose | Scope |
|------|---------|-------|
| `environment.d/*.conf` | Environment variables (XDG, FZF, VIMINIT, API keys) | Entire user session (GUI apps, terminals, systemd services) |
| `.zshenv` | Shell bootstrap (ZDOTDIR, PATH) | All zsh invocations (scripts, interactive, login) |
| `.zshrc` | Shell behavior (aliases, functions, plugins, completions, keybindings) | Interactive zsh sessions only |

**Where to add new settings:**

- **New environment variable** → `configs/environment.d/` (create new .conf or add to existing)
- **New PATH entry** → `configs/zsh/.zshenv`
- **New alias/function** → `configs/zsh/.zshrc`
- **New shell plugin** → Add git submodule to `configs/zsh/`, source in `.zshrc`

## ZSH Plugins

Git submodules in `configs/zsh/`:

- **zsh-autosuggestions**: Fish-like autosuggestions
- **zsh-syntax-highlighting**: Command syntax highlighting
- **zsh-history-substring-search**: History search with Up/Down arrows
- **spaceship**: Prompt theme

## Sensitive Data

Never commit:
- API keys or tokens
- Kerberos credentials
- SSH keys
- .env files with secrets

### Secret Storage (GNOME Keyring)

Secrets are stored in GNOME Keyring and loaded automatically on login:

```bash
# Store secrets interactively
secrets-store

# Store specific service
secrets-store anthropic
secrets-store gcloud
secrets-store github

# List stored secrets
secrets-store --list
```

**First-time setup:**
1. Login to niri session
2. Run `secrets-store` in terminal
3. Enter your API keys when prompted
4. Open a new terminal - secrets are available
5. On subsequent logins, secrets load automatically

**How it works:**
1. `gnome-keyring-daemon` starts with niri session
2. `load-secrets` script fetches secrets and exports to systemd/dbus
3. All apps (GUI, terminal, services) have access to secrets
4. `.zshenv` acts as fallback for SSH sessions
5. Keyring auto-unlocks on login (PAM integration)

**Supported secrets:**
| Variable | Keyring Service | Key |
|----------|-----------------|-----|
| `ANTHROPIC_VERTEX_PROJECT_ID` | anthropic | project_id |
| `CLOUD_ML_REGION` | anthropic | region |
| `GOOGLE_CLOUD_PROJECT` | gcloud | project_id |
| `GH_TOKEN` | github | token |

To add new secrets, update:
1. `scripts/secrets-store` - to prompt for the new secret
2. `scripts/load-secrets` - to export it at session start
3. `configs/zsh/.zshenv` - as fallback for SSH sessions

## Wallpapers

Default wallpaper location: `~/Pictures/Wallpapers/default.jpg`

Managed via Noctalia settings panel (Mod+Comma).
