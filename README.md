<div align="center">

# 🌊 Catbird Linux

## General Purpose Computing, Deshittified

</div>

### Project Status

1. This repository is still under construction!
2. A rebuild of the template is currently in progress.

### 📖 About this New Way of Building an Operating System

Catbird Linux is now adopting atomic / image-based architecture! It comes to
you as a bootc operating system image, assembled similarly to Bluefin and Bazzite,
using shared OCI layers. It is practically unbreakable, since the system core
is built and tested here in the cloud, before deployed to you, while your userpace
applications are separately built, tested, and maintained.

Catbird Linux no longer packs as many tools into the initial download, so you can get
up and going faster. You also have tremendous freedom in the applications you install,
including Podman / Docker containers from any of the popular Linux distributions. With
containers, you can run a mix of apps from various distributions, and even Windows, if
you so choose.

**In other words, you can now run just about anything imaginable.**

<div align="center">

[![Catbird Linux is now image based.](https://github.com/ab9il/AB9IL/raw/master/catbirdlinux-v4.jpg)]()

</div>

### ✨ What Makes this System Different?

- 🐧 **Fedora Linux Core:** This base image uses [Fedora Silverblue](https://fedoraproject.org/atomic-desktops/silverblue/).
- 🚀 **Enhancements from Project Bluefin:** Cloud-ready builds and deployment pipeline of [Project Bluefin](https://docs.projectbluefin.io/).
- 🌀 **Scrollable Tiling**: Navigate windows on an infinite horizontal ribbon using Niri, augmented by the [Noctalia](https://github.com/noctalia-dev/noctalia) desktop shell.
- 🛡️ **Frequent Security & Atomic Upgrades**: Images are rebuilt daily, pulling the latest upstream updates and packages. Updates apply atomically in the background.

---

### Get this image by _rebasing:_
**Note: image currently pinned to last working version.**
1. Install Bluefin, Bazzite, Aurora, or any Universal Blue Linux system.
2. Paste and execute these commands in the terminal:
```bash
sudo bootc switch --transport registry ghcr.io/ab9il/catbirdlinux:latest
sudo systemctl reboot
```
3. Run the software installer which will pull in items from FlatHub, HomeBrew, and also set up a Python virtual environment:
```bash
software-instaler.sh --catbird
```
4. Allow time for your Homebrew and Flatpak apps to download and install.

As your normal user, you can execute these as needed, in the terminal:

```bash
ujust install-default-apps    # Homebrew: the default Brewfile
ujust install-dev-tools       # Homebrew: the development Brewfile
ujust configure-dev-groups    # add yourself to docker and libvirt
ujust install-config          # re-apply the image defaults, backing up yours
```

First boot unpacks Homebrew and installs the default Flatpaks; both need a
network connection. Check them with `systemctl status brew-setup.service` and
`systemctl status flatpak-preinstall.service`.

### Switch back / Rollback

To revert to your previous image at any time:
```bash
sudo bootc rollback
```

---

### 🪟 Niri & Noctalia

[**Niri**](https://github.com/YaLTeR/niri) abandons the standard grid layout for a scrollable horizontal workspace. Windows never shrink uncontrollably; instead, they tile into columns that you can scroll through effortlessly.

To make the system immediately usable, `Catbird Linux` pairs Niri with **Noctalia**, a dedicated desktop shell providing:
- An integrated status bar
- Launcher / app switcher
- Native workspace overview for the scrolling layout

---

### 🏗️ Under the Hood

#### Repository Structure

```text
catbirdlinux/
├── Containerfile           # Image definitions pulling from uBlue base images
├── Justfile                # Management of image build and maintenance tasks
├── build_files/
│   └── build.sh            # Injects packages, configs, and COPR repos
├── system_files/
│   └── /etc, /usr...       # Injects files and configurations
├── .github/workflows/      # CI that builds images daily and on-push
└── disk_config/            # build-time metadata for drive and iso creation
└── docs/                   # documentation
```

#### Image Authenticity and Signing

Images are signed and authenticated using a Cosign key associated with this repository.

### Customizations

This image is based on [Project Bluefin](https://projectbluefin.io), built from the Universal Blue image template, and includes these customizations:

#### Added Applications (Runtime):

- **CLI tools (Homebrew)**:
  - Extra bling and conveniences for the Bash shell
  - Cosign (authentication keys for git, etc.)
  - Fzf / Ripgrep / terminal based search tools
  - Tor (The Onion Router)
  - Lazygit (git content manager)
  - Lf (file manager)
  - Neovim (text / code editor)
  - Sshuttle (ssh based tunneling / VPN)
  - Uv (Python manager)
- **GUI apps (Flatpak)**:
  - Audacity (audio editor)
  - Bazaar (Flatpak manager)
  - Bleachbit (system cleaner)
  - Bottles (run Windows apps)
  - Brave (web browser)
   - DistroShelf (container manager)
  - Filezilla (ftp client)
  - GIMP (image editor)
  - LibreOffice (office suite)
  - Obsidian (Markdown based note-taking)
  - Shotcut (video editor)
  - Transmission (bit torrent client)
  - VLC (media player)
  - Zathura (PDF reader)

#### Removed or Disabled

- Firefox (web browser)

#### Configuration Changes

- **Desktop Environment:**
  - Niri Scrolling Window Manager with Noctalia.
- **Software Defined Radio (SDR) Hardware Drivers:**
  - hackrf
  - hackrf-devel
  - rtl-sdr
  - rtl-sdr-devel
  - SoapySDR
  - SoapySDR-devel
  - soapy-rtlsdr
  - soapy-uhd
  - uhd (You still need to install a binary for your uhd radio.)
  - uhd-devel
- **Timekeeing:** Extra Chrony settings for tighter NTP clock sync.


_Last updated: [2026-11-09]_

### History

The Project began in 2019 as "Pemmican Linux" for web scraping and data science. It encompassed several successive respins of Linux Mint, Ubuntu, and Debian, and expanded in scope to include web development and media creation tools. Original distribution was via bit torrents and traditional iso files. It carried tools useful for data science, open source intelligence gathering, and creating multimedia content.

This is the fourth generation of Catbird Linux. Since adopting image-based Linux architecture and containerized / universal application packaging, it is a system which can truly operate on the frontiers of general purpose computing. The system is now distributed as a lightweight bootc image, and users install whatever software they want via Flatpaks, AppImages, Homebrew, or Docker images.

### 🤝 Community & Support

Built with ❤️ on top of [Universal Blue](https://universal-blue.org) and [Bluefin](https://projectbluefin.io).

- 💬 [Universal Blue Forums](https://universal-blue.discourse.group/)
- 💬 [Universal Blue Discord](https://discord.gg/WEu6BdFEtp)
- 📖 [Bluefin Discussions](https://github.com/ublue-os/bluefin/discussions)
- 📖 [Bootc Discussions](https://github.com/bootc-dev/bootc/discussions)
- 📖 [Book: The Era of Atomic Linux](https://skywavelinux.com/atomic-linux)

### Learn More

- [Universal Blue](https://universal-blue.org/)
- [bootc](https://containers.github.io/bootc/)
- [Project Bluefin contributing guide](https://docs.projectbluefin.io/contributing/)

### Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md).

