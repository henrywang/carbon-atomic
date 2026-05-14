#!/bin/bash
#
# install.sh - Setup script for ThinkPad X1 Carbon Fedora 43 configuration
#
# This script symlinks configuration files from this repository to your
# home directory. Run this after cloning the repo to set up your environment.
#

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Define the repo directory (the location of this script)
REPO_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  ThinkPad X1 Carbon Config Installer${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""

# ============================================================
# 0. Initialize git submodules (zsh plugins)
# ============================================================
echo -e "${YELLOW}Initializing git submodules...${NC}"
cd "$REPO_DIR"
git submodule update --init --recursive
echo "  ✓ Git submodules initialized"

# ============================================================
# 1. Create XDG Config Directories
# ============================================================
echo -e "${YELLOW}Creating config directories...${NC}"
mkdir -p ~/.config/niri
mkdir -p ~/.config/swayidle
mkdir -p ~/.config/ghostty
mkdir -p ~/.config/systemd/user
mkdir -p ~/.config/zsh
mkdir -p ~/.config/environment.d
mkdir -p ~/.config/vim/ftplugin
mkdir -p ~/.config/vim/autoload
mkdir -p ~/.config/git
mkdir -p ~/.config/lsd
mkdir -p ~/.config/xdg-desktop-portal
mkdir -p ~/.local/bin
mkdir -p ~/.local/share/vim/plugged
mkdir -p ~/.local/share/applications
mkdir -p ~/Apps
mkdir -p ~/.cache/vim/{swap,backup,undo}
mkdir -p ~/.cache/wget
mkdir -p ~/Pictures/Wallpapers
mkdir -p ~/Pictures/Screenshots

# ============================================================
# 2. Symlink Bash Configuration (login shell, auto-starts niri)
# ============================================================
echo -e "${YELLOW}Linking Bash configuration...${NC}"

if [ -f "$REPO_DIR/configs/bash/.bash_profile" ]; then
    ln -sf "$REPO_DIR/configs/bash/.bash_profile" ~/.bash_profile
    echo "  ✓ .bash_profile"
fi

# ============================================================
# 3. Symlink ZSH Configuration (used by ghostty)
# ============================================================
echo -e "${YELLOW}Linking ZSH configuration...${NC}"

# .zshenv needs to be in both locations:
# - ~/.zshenv: for SSH/fallback when ZDOTDIR isn't set
# - ~/.config/zsh/.zshenv: for graphical sessions where environment.d sets ZDOTDIR
if [ -f "$REPO_DIR/configs/zsh/.zshenv" ]; then
    ln -sf "$REPO_DIR/configs/zsh/.zshenv" ~/.zshenv
    ln -sf "$REPO_DIR/configs/zsh/.zshenv" ~/.config/zsh/.zshenv
    echo "  ✓ .zshenv"
fi

# Main zshrc
if [ -f "$REPO_DIR/configs/zsh/.zshrc" ]; then
    ln -sf "$REPO_DIR/configs/zsh/.zshrc" ~/.config/zsh/.zshrc
    echo "  ✓ .zshrc"
fi

# ZSH plugins (git submodules)
for plugin in zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search spaceship; do
    if [ -d "$REPO_DIR/configs/zsh/$plugin" ]; then
        ln -sfn "$REPO_DIR/configs/zsh/$plugin" ~/.config/zsh/$plugin
        echo "  ✓ $plugin"
    fi
done

# ============================================================
# 2b. Symlink Environment Variables (systemd environment.d)
# ============================================================
echo -e "${YELLOW}Linking environment.d configuration...${NC}"

for conf in "$REPO_DIR/configs/environment.d/"*.conf; do
    if [ -f "$conf" ]; then
        conf_name=$(basename "$conf")
        ln -sf "$conf" ~/.config/environment.d/"$conf_name"
        echo "  ✓ $conf_name"
    fi
done

# ============================================================
# 3. Symlink VIM Configuration
# ============================================================
echo -e "${YELLOW}Linking VIM configuration...${NC}"

# Main vimrc
if [ -f "$REPO_DIR/configs/vim/vimrc" ]; then
    ln -sf "$REPO_DIR/configs/vim/vimrc" ~/.config/vim/vimrc
    echo "  ✓ vimrc"
fi

# ftplugin files
for ftplugin in "$REPO_DIR/configs/vim/ftplugin/"*.vim; do
    if [ -f "$ftplugin" ]; then
        ftplugin_name=$(basename "$ftplugin")
        ln -sf "$ftplugin" ~/.config/vim/ftplugin/"$ftplugin_name"
        echo "  ✓ ftplugin/$ftplugin_name"
    fi
done

# ============================================================
# 4. Symlink Git Configuration
# ============================================================
echo -e "${YELLOW}Linking Git configuration...${NC}"

for gitconfig in "$REPO_DIR/configs/git/"*; do
    if [ -f "$gitconfig" ]; then
        config_name=$(basename "$gitconfig")
        ln -sf "$gitconfig" ~/.config/git/"$config_name"
        echo "  ✓ git/$config_name"
    fi
done

# ============================================================
# 5. Symlink lsd Configuration
# ============================================================
echo -e "${YELLOW}Linking lsd configuration...${NC}"

if [ -f "$REPO_DIR/configs/lsd/config.yaml" ]; then
    ln -sf "$REPO_DIR/configs/lsd/config.yaml" ~/.config/lsd/config.yaml
    echo "  ✓ lsd config"
fi

if [ -f "$REPO_DIR/configs/lsd/colors.yaml" ]; then
    ln -sf "$REPO_DIR/configs/lsd/colors.yaml" ~/.config/lsd/colors.yaml
    echo "  ✓ lsd colors"
fi

# ============================================================
# 6. Symlink Niri & Desktop Configuration
# ============================================================
echo -e "${YELLOW}Linking desktop configuration...${NC}"

# Niri window manager config
if [ -f "$REPO_DIR/configs/niri/config.kdl" ]; then
    ln -sf "$REPO_DIR/configs/niri/config.kdl" ~/.config/niri/config.kdl
    echo "  ✓ niri config"
fi

# Swayidle config
if [ -f "$REPO_DIR/configs/swayidle/config" ]; then
    ln -sf "$REPO_DIR/configs/swayidle/config" ~/.config/swayidle/config
    echo "  ✓ swayidle config"
fi

# Ghostty terminal config
if [ -f "$REPO_DIR/configs/ghostty/config" ]; then
    ln -sf "$REPO_DIR/configs/ghostty/config" ~/.config/ghostty/config
    echo "  ✓ ghostty config"
fi

# Noctalia shell config (symlink entire directory)
if [ -d "$REPO_DIR/configs/noctalia" ]; then
    rm -rf ~/.config/noctalia
    ln -sfn "$REPO_DIR/configs/noctalia" ~/.config/noctalia
    echo "  ✓ noctalia config"
fi

# XDG Desktop Portal config (niri-specific portal settings)
if [ -f "$REPO_DIR/configs/xdg-desktop-portal/portals.conf" ]; then
    ln -sf "$REPO_DIR/configs/xdg-desktop-portal/portals.conf" ~/.config/xdg-desktop-portal/portals.conf
    echo "  ✓ xdg-desktop-portal config"
fi

# Fcitx5 input method config
if [ -d "$REPO_DIR/configs/fcitx5" ]; then
    mkdir -p ~/.config/fcitx5
    ln -sf "$REPO_DIR/configs/fcitx5/profile" ~/.config/fcitx5/profile
    ln -sf "$REPO_DIR/configs/fcitx5/config" ~/.config/fcitx5/config
    echo "  ✓ fcitx5 config"
fi

# Claude Code settings
if [ -f "$REPO_DIR/configs/claude/settings.json" ]; then
    mkdir -p ~/.claude
    ln -sf "$REPO_DIR/configs/claude/settings.json" ~/.claude/settings.json
    echo "  ✓ claude settings"
fi

# ============================================================
# 7. Symlink Scripts to ~/.local/bin
# ============================================================
echo -e "${YELLOW}Linking scripts...${NC}"

for script in "$REPO_DIR/scripts/"*; do
    if [ -f "$script" ]; then
        script_name=$(basename "$script")
        ln -sf "$script" ~/.local/bin/"$script_name"
        chmod +x ~/.local/bin/"$script_name"
        echo "  ✓ $script_name"
    fi
done

# ============================================================
# 8. Symlink Systemd User Services
# ============================================================
echo -e "${YELLOW}Linking systemd user services...${NC}"

for unit in "$REPO_DIR/systemd/"*.{service,timer}; do
    if [ -f "$unit" ]; then
        unit_name=$(basename "$unit")
        ln -sf "$unit" ~/.config/systemd/user/"$unit_name"
        echo "  ✓ $unit_name"
    fi
done

# ============================================================
# 9. Reload Systemd and Enable Services
# ============================================================
echo -e "${YELLOW}Reloading systemd user daemon...${NC}"
systemctl --user daemon-reload

# Enable the session target services (don't start yet, wait for graphical session)
echo -e "${YELLOW}Enabling user services...${NC}"
systemctl --user enable swayidle.service 2>/dev/null || true
systemctl --user enable noctalia.service 2>/dev/null || true
systemctl --user enable gh-token-reminder.timer 2>/dev/null || true

# ============================================================
# 10. Install vim-plug
# ============================================================
if [ ! -f ~/.config/vim/autoload/plug.vim ]; then
    echo -e "${YELLOW}Installing vim-plug...${NC}"
    curl -fLo ~/.config/vim/autoload/plug.vim --create-dirs \
        https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
    echo "  ✓ vim-plug installed"
fi

# ============================================================
# 12. Setup Flatpak and Install Desktop Apps
# ============================================================
echo -e "${YELLOW}Setting up Flatpak...${NC}"
if ! flatpak remote-list | grep -q flathub; then
    flatpak remote-add --user --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    echo "  ✓ Flathub repository added"
else
    echo "  ✓ Flathub repository already configured"
fi

echo -e "${YELLOW}Installing Flatpak apps...${NC}"
if ! flatpak list --user | grep -q com.slack.Slack; then
    flatpak install --user -y flathub com.slack.Slack
    echo "  ✓ Slack installed"
else
    echo "  ✓ Slack already installed"
fi

if ! flatpak list --user | grep -q md.obsidian.Obsidian; then
    flatpak install --user -y flathub md.obsidian.Obsidian
    echo "  ✓ Obsidian installed"
else
    echo "  ✓ Obsidian already installed"
fi

# Configure Flatpak apps for Wayland (Electron apps need explicit Ozone platform)
echo -e "${YELLOW}Configuring Flatpak apps for Wayland...${NC}"
flatpak override --user --socket=wayland --socket=session-bus \
    --env=ELECTRON_OZONE_PLATFORM_HINT=wayland \
    --env=ELECTRON_ENABLE_WAYLAND_IME=1 \
    com.slack.Slack
echo "  ✓ Slack Wayland + IME override"
flatpak override --user --socket=wayland --socket=session-bus --socket=system-bus \
    --env=ELECTRON_OZONE_PLATFORM_HINT=wayland \
    --env=ELECTRON_ENABLE_WAYLAND_IME=1 \
    md.obsidian.Obsidian
echo "  ✓ Obsidian Wayland + IME override"

# ============================================================
# 13. Install AI CLI Tools (user-space)
# ============================================================
echo -e "${YELLOW}Installing AI CLI tools...${NC}"

# Configure npm to use user directory (avoids /usr which is read-only in bootc)
npm config set prefix ~/.npm-global 2>/dev/null || true

# Gemini CLI
if ! command -v gemini &>/dev/null; then
    npm install -g @google/gemini-cli
    echo "  ✓ Gemini CLI"
else
    echo "  ✓ Gemini CLI (already installed)"
fi

# Claude Code
if ! command -v claude &>/dev/null; then
    curl -fsSL https://claude.ai/install.sh | bash
    echo "  ✓ Claude Code"
else
    echo "  ✓ Claude Code (already installed)"
fi

# OpenCode
if ! command -v opencode &>/dev/null; then
    curl -fsSL https://opencode.ai/install | bash
    echo "  ✓ OpenCode"
else
    echo "  ✓ OpenCode (already installed)"
fi

# ============================================================
# Done!
# ============================================================
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Setup Complete!${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo -e "Next steps:"
echo -e "  1. Log out and log back in (or run 'zsh') to use zsh"
echo -e "  2. Run 'vim +PlugInstall +qall' to install vim plugins"
echo -e "  3. In vim, run ':CocInstall coc-pyright coc-toml coc-yaml coc-json coc-clangd coc-rust-analyzer coc-go coc-sh'"
echo -e "  4. Log out and select 'niri' from the session menu"
echo -e "  5. Run 'secrets-store' to set up API keys in keyring"
echo -e "  6. Place your wallpaper at ~/Pictures/Wallpapers/default.jpg"
echo -e "  7. Run 'gcloud auth login' to authenticate Google Cloud"
echo -e "  8. Run 'gh auth login' to authenticate GitHub CLI"
echo ""
echo -e "${YELLOW}Configuration files are symlinked. Edit them in:${NC}"
echo -e "  $REPO_DIR/configs/"
echo ""
echo -e "${YELLOW}Tip: To apply niri config changes, press Mod+Shift+R${NC}"
