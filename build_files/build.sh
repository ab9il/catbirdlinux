#!/bin/bash

set -ouex pipefail

log() {
    echo "=== $* ==="
}

# Copy the contents of system_files/ of the git repo to /
cp -avf "/ctx/system_files"/. /

# Get the Fedora version
source /etc/os-release
RELEASE="${VERSION_ID:-unknown}"

#######################################################################
## Install Copr Packages
#######################################################################

log "Enable Copr repos..."
COPR_REPOS=(
    agriffis/neovim-nightly # neovim nightly builds
    che/nerd-fonts          # nerd fonts and symbols
    errornointernet/packages
    heus-sueh/packages # for matugen/swww
    leloubil/wl-clip-persist
    lionheartp/Hyprland # noctalia-git and noctalia-greeter-git
    lukasfr/ripgrep-all # ripgrep-all
    tofik/sway
    ulysg/xwayland-satellite
)

for repo in "${COPR_REPOS[@]}"; do
    # Try to enable the repo, but don't fail the build if it doesn't support this Fedora version
    if ! dnf5 -y copr enable "$repo" 2>&1; then
        log "Warning: Failed to enable COPR repo $repo (may not support Fedora $RELEASE)"
    fi
done

COPR_PKGS=(
    neovim
    noctalia-git
    noctalia-greeter-git
    python3-neovim
    nerd-fonts
    ripgrep-all
    wl-clip-persist
)

log "Installing Copr packages..."
dnf5 install --setopt=install_weak_deps=False -y \
    "${COPR_PKGS[@]}"

log "Disable Copr repos to get rid of clutter..."
for repo in "${COPR_REPOS[@]}"; do
    dnf5 -y copr disable "$repo"
done

#######################################################################
## Install Non-Copr Packages
#######################################################################

# Note that these fedora font packages are preinstalled in the
# bluefin-dx image, along with the SymbolsNerdFont which doesn't
# have an associated fedora package:
#
#   adobe-source-code-pro-fonts
#   google-droid-sans-fonts
#   google-noto-sans-cjk-fonts
#   google-noto-color-emoji-fonts
#   jetbrains-mono-fonts
#
# Because the nerd font symbols are mapped correctly, we can get
# nerd font characters anywhere.
FONTS=(
    fira-code-fonts
    fontawesome-fonts-all
    google-noto-emoji-fonts
    levien-inconsolata-fonts
    mathjax-typewriter-fonts
    overpass-fonts
    overpass-mono-fonts
    polarsys-b612-fonts
    urw-base35-fonts
)

#######################################################################
# Additional System Applications (not default in Bluefin)
#######################################################################

ADDITIONAL_SYSTEM_APPS=(
    aria2
    bat
    cliphist
    distrobox
    fuzzel
    glow
    parallel
    poppler
    poppler-utils
    ripgrep
    sshuttle
    tor
    wl-clipboard
    # --- software-defined-radio ---
    hackrf
    hackrf-devel
    rtl-sdr
    rtl-sdr-devel
    SoapySDR
    SoapySDR-devel
    soapy-rtlsdr
    soapy-uhd
    texlive-collection-fontsrecommended
    texlive-collection-xetex
    texlive-latex
    uhd
    uhd-devel
)

#######################################################################
# Supplemental Packages for the Niri Session
#######################################################################
SESSION_SUPP_PKGS=(
    brightnessctl
    ddcutil
    grim
    slurp
    blueman
    bluez
    bluez-tools
    gnome-bluetooth
    gvfs
    libgtop2
    nautilus
    oo7-daemon
    pam_oo7
    pamixer
    pavucontrol
    pipewire
    playerctl
    ptyxis
    swappy
    upower
    wget2
    wireplumber
    xdg-desktop-portal-gnome
    xdg-desktop-portal-gtk
)

#######################################################################
# Niri
#######################################################################
NIRI_PKGS=(
    adw-gtk3-theme
    gcr
    greetd
    niri
    sound-theme-freedesktop
    xwayland-satellite
)

#######################################################################
# Variant-specific additions
#######################################################################

VARIANTS_APPS=(
    toolbox
    qt5ct
    qt6ct
)

# On Bazzite variants, toolbox may have been removed by the base image.
# Re-install it so it is always available on Bazzite builds.
log "Installing variant-specific packages..."
# shellcheck source=/dev/null
source /etc/os-release

if [[ "${ID:-}" == "bazzite" || "${ID_LIKE:-}" == *"bazzite"* ]]; then
    log "Bazzite variant detected — installing variant packages..."
    # we do all package installs in one rpm-ostree command
    # so that we create minimal layers in the final image
    dnf5 install --skip-broken --setopt=install_weak_deps=False -y \
        "${FONTS[@]}" \
        "${NIRI_PKGS[@]}" \
        "${ADDITIONAL_SYSTEM_APPS[@]}" \
        "${SESSION_SUPP_PKGS[@]}" \
        "${VARIANTS_APPS[@]}"
else
    log "Non-Bazzite variant — skipping variant packages."
    # we do all package installs in one rpm-ostree command
    # so that we create minimal layers in the final image
    dnf5 install --setopt=install_weak_deps=False -y \
        "${FONTS[@]}" \
        "${NIRI_PKGS[@]}" \
        "${ADDITIONAL_SYSTEM_APPS[@]}" \
        "${SESSION_SUPP_PKGS[@]}"
fi

log "Removing excluded packages..."
# Packages to exclude - common to all versions
EXCLUDED_PACKAGES=(
    cosign
    fedora-bookmarks
    fedora-chromium-config
    fedora-chromium-config-gnome
    firefox
    firefox-langpacks
    gdm
    gnome-extensions-app
    gnome-shell-extension-background-logo
    gnome-software
    gnome-software-rpm-ostree
    gnome-terminal-nautilus
    podman-docker
    yelp
)

# Remove excluded packages if they are installed
if [[ "${#EXCLUDED_PACKAGES[@]}" -gt 0 ]]; then
    readarray -t INSTALLED_EXCLUDED < <(rpm -qa --queryformat='%{NAME}\n' "${EXCLUDED_PACKAGES[@]}" 2>/dev/null || true)
    if [[ "${#INSTALLED_EXCLUDED[@]}" -gt 0 ]]; then
        dnf5 -y remove "${INSTALLED_EXCLUDED[@]}"
    else
        echo "No excluded packages found to remove."
    fi
fi

###############################################################################
# Install Starship
###############################################################################
# Upstream's recommended install for Linux is its own installer, not a
# package manager; the popular atim/starship COPR is not affiliated with the
# project and lags releases.

log "Installing starship..."
STARSHIP_INSTALLER="$(mktemp)"
trap 'rm -f -- "${STARSHIP_INSTALLER}"' EXIT

curl --fail --retry 3 --silent --show-error --location \
    --proto '=https' --proto-redir '=https' \
    --output "${STARSHIP_INSTALLER}" \
    https://starship.rs/install.sh

sh "${STARSHIP_INSTALLER}" --yes \
    --bin-dir /usr/bin \
    --platform unknown-linux-gnu \
    --arch x86_64 \
    --version v1.22.0

test -x /usr/bin/starship
/usr/bin/starship --version >/dev/null

log "Package installation complete..."

###############################################################################
# Set up the greeter
###############################################################################
mkdir -p /etc/greetd
cat >/etc/greetd/config.toml <<'EOF'
# Written during the image build. Replaced on every image update.
[terminal]
vt = 1

[default_session]
command = "/usr/bin/noctalia-greeter-session -- --session niri"
user = "greeter"
EOF

# mkdir -p /etc/pam.d
# cat >/etc/pam.d/greetd <<'EOF'
# # Written during the image build. Replaced on every image update.
# # Replaces vendor default on every build.
# auth     optional      pam_gnome_keyring.so
# auth     required      pam_env.so
# auth     sufficient    pam_unix.so try_first_pass likeauth nullok
# auth     required      pam_deny.so
# account  sufficient    pam_permit.so
# session  optional      pam_gnome_keyring.so auto_start
# session  required      pam_limits.so
# session  required      pam_systemd.so
# session  optional      pam_permit.so
# EOF

# enable the greeter
systemctl enable greetd.service
systemctl set-default graphical.target

# enable oo7 daemon
systemctl --global enable oo7-daemon.service

log "Creating greeter system user..."
systemd-sysusers /usr/lib/sysusers.d/greeter.conf

# test for account exieting at build time
getent passwd greeter >/dev/null || {
    echo "greeter user missing"
    exit 1
}

# test for Niri session existence
test -f /usr/share/wayland-sessions/niri.desktop
