# Fedora 43 Bootc Image for ThinkPad X1 Carbon
# Wayland desktop with niri + Noctalia shell
FROM quay.io/fedora/fedora-bootc:43

# ============================================================
# 1. Set Locale (English default + Chinese for Fcitx5 input)
# ============================================================
RUN dnf -y install glibc-langpack-en glibc-langpack-zh && \
    echo "LANG=en_US.UTF-8" > /etc/locale.conf
ENV LANG=en_US.UTF-8

# ============================================================
# 2. Set DNF releasever (not set in bootc container)
# ============================================================
RUN mkdir -p /etc/dnf/vars && echo "43" > /etc/dnf/vars/releasever

# ============================================================
# 3. Enable COPR Repositories, Terra, and RPM Fusion Nonfree
# ============================================================
# Note: niri is now in Fedora base repos (no COPR needed)
RUN dnf -y install 'dnf5-plugins' && \
    dnf copr enable -y pgdev/ghostty && \
    dnf install -y --nogpgcheck --repofrompath 'terra,https://repos.fyralabs.com/terra$releasever' terra-release && \
    dnf install -y https://download1.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-43.noarch.rpm

# ============================================================
# 4. Install Core System & ThinkPad Packages
# ============================================================
RUN dnf -y install \
    # Window Manager & Shell
    niri noctalia-shell \
    # Idle Service
    swayidle \
    # Night Light
    wlsunset \
    # Screenshot & Recording
    grim slurp wf-recorder \
    # Clipboard
    wl-clipboard cliphist \
    # Desktop Utilities
    imv evince fuzzel zenity \
    # Shell
    zsh \
    # Editors
    vim \
    # Terminal
    ghostty \
    # Browsers
    chromium firefox \
    # Media
    mpv \
    # Office Suite
    libreoffice \
    # Calculator
    gnome-calculator \
    # ThinkPad X1 Carbon Hardware Support
    linux-firmware \
    # alsa-sof-firmware: firmware binary for Intel SOF audio driver
    # alsa-ucm: UCM profiles that tell PipeWire how to use ThinkPad mics/speakers
    alsa-sof-firmware alsa-ucm \
    tlp tlp-rdw \
    thermald \
    bolt \
    fwupd \
    # Intel Graphics (VA-API) - iHD driver with non-free shaders (RPM Fusion)
    libva libva-utils intel-gpu-tools intel-media-driver \
    # WiFi
    NetworkManager-wifi wpa_supplicant \
    # Bluetooth
    bluez bluez-tools \
    # Audio (PipeWire)
    pipewire pipewire-pulseaudio pipewire-alsa wireplumber \
    # Media Control
    playerctl \
    # Fingerprint Reader
    fprintd \
    # Brightness & Backlight
    brightnessctl \
    # Webcam
    libcamera \
    # Power Management (TLP handles profiles, no power-profiles-daemon needed)
    \
    # TPM2 for LUKS auto-unlock (clamshell/dock mode)
    tpm2-tools tpm2-tss tpm2-abrmd \
    # Notifications & Desktop Integration
    libnotify \
    xdg-desktop-portal-gnome \
    # D-Bus session launcher (for niri startup)
    dbus-daemon \
    # Secret Storage (libsecret backend)
    gnome-keyring libsecret \
    # Printing
    cups cups-client cups-filters \
    # Chinese Input Method
    fcitx5 fcitx5-chinese-addons fcitx5-gtk fcitx5-qt fcitx5-configtool \
    # Development Tools
    nodejs npm yarnpkg git gh glab curl wget \
    # Build Tools
    cmake gcc-c++ make just \
    # File Tools
    rsync \
    # Rust Development
    rust cargo rustfmt clippy \
    # Go Development
    golang \
    # Python Development
    python3-devel python3-pip python3-virtualenv \
    # Fedora Packaging & Build Tools
    koji mock fedpkg tmt+all \
    # Container Tools
    podman skopeo buildah toolbox \
    # Flatpak (for Slack and other desktop apps)
    flatpak \
    # FZF and CLI tools for zsh
    fzf lsd \
    # Fonts
    google-noto-fonts-common \
    google-noto-sans-fonts \
    google-noto-sans-mono-fonts \
    # Utils
    unzip jq ripgrep fd-find ShellCheck ImageMagick lshw fuse3 \
    # Automation
    ansible-core \
    # Key remapping daemon
    keyd \
    # Virtualization (libvirt + QEMU)
    libvirt libvirt-client qemu-kvm virt-viewer \
    # VM Disk Tools
    libguestfs-tools guestfs-tools \
    # Beaker
    beaker-client && \
    # Remove non-ASCII filenames in docs only (breaks ostree deploy)
    # Do NOT clean /usr/share/zsh or /usr/share/polkit-1 - they contain code
    find /usr/share/doc /usr/share/man /usr/share/locale -name "*[^ -~]*" -delete 2>/dev/null || true

# ============================================================
# 4a. Fix RPM database for bootc compatibility
# ============================================================
# Force /var/lib/rpm to be a symlink to the image-backed store
# This ensures rpm -qa works correctly on deployed bootc systems
RUN rm -rf /var/lib/rpm && \
    ln -s ../../usr/lib/sysimage/rpm /var/lib/rpm

# ============================================================
# 4b. Install Hack Nerd Font
# ============================================================
RUN mkdir -p /usr/share/fonts/hack-nerd-font && \
    curl -fLo /tmp/Hack.zip https://github.com/ryanoasis/nerd-fonts/releases/download/v3.3.0/Hack.zip && \
    unzip /tmp/Hack.zip -d /usr/share/fonts/hack-nerd-font && \
    rm /tmp/Hack.zip && \
    fc-cache -fv

# ============================================================
# 4c. Inject missing Intel Wi-Fi Firmware (Gala Peak)
# ============================================================
RUN mkdir -p /usr/lib/firmware/intel/iwlwifi && \
    curl -fLo /usr/lib/firmware/intel/iwlwifi/iwlwifi-ma-b0-gf-a0-89.ucode \
        "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/intel/iwlwifi/iwlwifi-ma-b0-gf-a0-89.ucode" && \
    curl -fLo /usr/lib/firmware/intel/iwlwifi/iwlwifi-ma-b0-gf-a0.pnvm \
        "https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git/plain/intel/iwlwifi/iwlwifi-ma-b0-gf-a0.pnvm" && \
    ln -sf /usr/lib/firmware/intel/iwlwifi/iwlwifi-ma-b0-gf-a0-89.ucode /usr/lib/firmware/iwlwifi-ma-b0-gf-a0-89.ucode && \
    ln -sf /usr/lib/firmware/intel/iwlwifi/iwlwifi-ma-b0-gf-a0.pnvm /usr/lib/firmware/iwlwifi-ma-b0-gf-a0.pnvm

# ============================================================
# 5. Install testing-farm CLI (COPR)
# ============================================================
RUN dnf copr enable -y @testing-farm/stable && \
    dnf install -y testing-farm

# ============================================================
# 5b. Install Python CLI Tools
# ============================================================
RUN pip install --root-user-action=ignore \
    awscli \
    azure-cli \
    python-openstackclient

# ============================================================
# 5c. Install Google Cloud CLI (DNF repository)
# ============================================================
COPY <<EOF /etc/yum.repos.d/google-cloud-sdk.repo
[google-cloud-cli]
name=Google Cloud CLI
baseurl=https://packages.cloud.google.com/yum/repos/cloud-sdk-el10-x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=0
gpgkey=https://packages.cloud.google.com/yum/doc/rpm-package-key-v10.gpg
EOF
RUN dnf install -y libxcrypt-compat google-cloud-cli

# ============================================================
# 5d. Install Zed Editor
# ============================================================
RUN curl -fsSL https://zed.dev/install.sh | sh && \
    mv ~/.local/zed.app /usr/local/lib/zed.app && \
    ln -sf /usr/local/lib/zed.app/bin/zed /usr/local/bin/zed

# ============================================================
# 5e. Install Yazi File Manager
# ============================================================
RUN curl -fLo /tmp/yazi.zip https://github.com/sxyazi/yazi/releases/latest/download/yazi-x86_64-unknown-linux-gnu.zip && \
    unzip /tmp/yazi.zip -d /tmp && \
    mv /tmp/yazi-x86_64-unknown-linux-gnu/yazi /usr/local/bin/ && \
    mv /tmp/yazi-x86_64-unknown-linux-gnu/ya /usr/local/bin/ && \
    rm -rf /tmp/yazi.zip /tmp/yazi-x86_64-unknown-linux-gnu

# ============================================================
# 6. Copy System Configuration Files
# ============================================================

# udev rules for ThinkPad power management
COPY configs/udev/99-thinkpad-pwr.rules /etc/udev/rules.d/

# Power management script
COPY scripts/tp-autopower /usr/local/bin/
RUN chmod +x /usr/local/bin/tp-autopower

# ============================================================
# 7. Configure Lid Close Behavior (Clamshell Mode for Docking)
# ============================================================
RUN mkdir -p /etc/systemd/logind.conf.d/
COPY <<EOF /etc/systemd/logind.conf.d/99-dock-behavior.conf
[Login]
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF

# ============================================================
# 8. Install Kerberos Client
# ============================================================
RUN dnf install -y krb5-workstation

# ============================================================
# 8b. Configure Kerberos (edit configs/krb5/krb5.conf for your realm)
# ============================================================
COPY configs/krb5/krb5.conf /etc/krb5.conf

# ============================================================
# 8c. Configure Chromium Kerberos SSO (edit configs/chromium/policies/managed/ for your domain)
# ============================================================
COPY configs/chromium/policies/managed/redhat-kerberos.json /etc/chromium/policies/managed/

# ============================================================
# 8c2. Configure Chromium for Native Wayland
# ============================================================
RUN mkdir -p /etc/chromium
COPY <<EOF /etc/chromium/chromium.conf
CHROMIUM_FLAGS="--ozone-platform=wayland --enable-wayland-ime --enable-features=VaapiVideoDecoder,VaapiVideoEncoder"
EOF

# ============================================================
# 8d. Configure Firefox Kerberos SSO (edit configs/firefox/policies/ for your domain)
# ============================================================
COPY configs/firefox/policies/policies.json /usr/lib64/firefox/distribution/policies.json

# ============================================================
# 8e. Configure keyd for CAPSLOCK -> ESC/CTRL remap
# ============================================================
COPY configs/keyd/default.conf /etc/keyd/default.conf

# ============================================================
# 8f. Fix swtpm SELinux label for libvirt TPM emulation
# ============================================================
# Container builds don't apply SELinux file contexts automatically,
# so swtpm keeps generic bin_t instead of swtpm_exec_t.
# On ostree /usr is read-only, so it must be fixed during build.
RUN restorecon -v /usr/bin/swtpm

# ============================================================
# 10. User Creation (manual on first boot)
# ============================================================
# Login as root on first boot and run:
#   useradd -u 1000 -G wheel,libvirt,mock -c "Xiaofeng Wang" -d /var/home/xiaofwan -s /bin/bash -m xiaofwan
#   echo 'xiaofwan:YOUR_PASSWORD' | chpasswd
# After reboot, pull system groups and add user (see README Step 6)

# ============================================================
# 11. Configure Passwordless Sudo for wheel group
# ============================================================
COPY --chmod=440 <<EOF /etc/sudoers.d/wheel-nopasswd
%wheel ALL=(ALL) NOPASSWD: ALL
EOF

# ============================================================
# 11b. Configure dracut for TPM2 auto-unlock
# ============================================================
# Ensure TPM2 and btrfs modules are always in initramfs
RUN mkdir -p /usr/lib/dracut/dracut.conf.d
COPY <<EOF /usr/lib/dracut/dracut.conf.d/tpm2-luks.conf
# TPM2 support for LUKS auto-unlock (clamshell/dock mode)
add_dracutmodules+=" tpm2-tss systemd-pcrphase "
# Ensure btrfs is included
filesystems+=" btrfs "
EOF

# Add TPM2 kernel cmdline option for LUKS auto-unlock
RUN mkdir -p /usr/lib/kernel/cmdline.d && \
    echo "rd.luks.options=tpm2-device=auto" > /usr/lib/kernel/cmdline.d/50-tpm2-luks.conf

# Regenerate initramfs with TPM2 modules (bootc uses /usr/lib/modules not /boot)
RUN set -x; kver=$(cd /usr/lib/modules && echo *); dracut -vf /usr/lib/modules/$kver/initramfs.img $kver

# ============================================================
# 11c. First-boot TPM2 enrollment script
# ============================================================
# Automatically enrolls TPM2 on first boot using default passphrase
# User should change LUKS passphrase and re-enroll TPM after first login
RUN cat <<'EOF' > /usr/local/bin/tpm2-enroll
#!/bin/bash
# Wait for the device to be fully ready
sleep 2

# Extract the UUID of the LUKS device from crypttab
LUKS_UUID=$(awk '{if($1 ~ /^luks/) print $2}' /etc/crypttab | sed 's/UUID=//')

if [ -n "$LUKS_UUID" ]; then
    echo "Enrolling TPM2 for device: $LUKS_UUID"

    # Enroll the device
    echo "foobar" | systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+7 "/dev/disk/by-uuid/$LUKS_UUID"

    # Add tpm2-device=auto to crypttab for future reference
    sed -i '/luks/ s/$/,tpm2-device=auto/' /etc/crypttab

    # Note: dracut can't run on bootc (managed /boot)
    # TPM auto-unlock works via kernel cmdline rd.luks.options added by grub

    # Self-destruct: disable the service
    systemctl disable tpm2-first-boot-enroll.service

    echo "TPM2 enrolled. Reboot to test auto-unlock."
else
    echo "Could not find LUKS UUID in crypttab"
    exit 1
fi
EOF
RUN chmod +x /usr/local/bin/tpm2-enroll

# ============================================================
# 11d. First-boot TPM2 enrollment service
# ============================================================
# ConditionFirstBoot can be unreliable on ostree; script self-disables after running
COPY <<EOF /etc/systemd/system/tpm2-first-boot-enroll.service
[Unit]
Description=Enroll TPM2 for LUKS auto-unlock (one-time)
After=local-fs.target cryptsetup.target
Wants=cryptsetup.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/tpm2-enroll
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF

# ============================================================
# 12. Enable System Services
# ============================================================
# Mask systemd-remount-fs.service: fails on bootc (overlay doesn't support remount reconfigure)
RUN systemctl enable tlp thermald bolt keyd bluetooth libvirtd cups NetworkManager tpm2-first-boot-enroll && \
    systemctl disable sshd && \
    systemctl mask brltty.path brltty.service brltty-built-in.service systemd-oomd.service systemd-oomd.socket systemd-remount-fs.service

# ============================================================
# 14. Remove added repositories
# ============================================================
RUN rm -f /etc/yum.repos.d/google-cloud-sdk.repo \
         /etc/yum.repos.d/_copr:*.repo \
         /etc/yum.repos.d/terra.repo \
         /etc/yum.repos.d/rpmfusion-nonfree*.repo && \
    dnf clean all

# ============================================================
# 15. Cleanup for bootc lint (preserve /var/lib/rpm symlink)
# ============================================================
RUN find /var/log -type f -delete 2>/dev/null || true && \
    rm -rf /var/cache/dnf/* /var/tmp/* /tmp/* && \
    find /var -uid 1001 -exec chown root:root {} \; 2>/dev/null || true

# ============================================================
# 16. Verify Image Integrity
# ============================================================
RUN bootc container lint
