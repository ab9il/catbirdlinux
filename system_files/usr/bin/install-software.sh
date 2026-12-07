#!/bin/bash

FLAT_DEFAULT=(
    com.brave.Browser
    com.ranfdev.DistroShelf
    com.saivert.pwvucontrol
    com.transmissionbt.Transmission
    com.usebottles.bottles
    io.github.kolunmi.Bazaar
    md.obsidian.Obsidian
    org.audacityteam.Audacity
    org.bleachbit.BleachBit
    org.filezillaproject.Filezilla
    org.gimp.GIMP
    org.gnome.Loupe
    org.pwmt.zathura
    org.shotcut.Shotcut
    org.videolan.VLC
    us.zoom.Zoom
)

FLAT_CATBIRD=(
    org.libreoffice.LibreOffice
)

FLAT_SKYWAVE=(
    com.w1hkj.fldigi
    net.oz9aec.Gpredict
    com.js8call.JS8Call
    de.haeckerfelix.Shortwave
    io.sourceforge.wsjt.wsjtx
)

FLAT_REMOVALS=(
    org.gnome.TextEditor
)

BREW_ITEMS=(
    asciidoc
    aria2
    cosign
    fd
    lazygit
    lf
    npm
    odt2txt
    pandoc
    pandoc-crossref
    tgpt
    unrar
    uv
)

PIP_ITEMS=(
    ipython
    jq
    numba
    numpy
    pandas
    scipy
    sshuttle
    sympy
)

export FLAT_CATBIRD
export FLAT_DEFAULT
export FLAT_REMOVALS
export FLAT_SKYWAVE
export BREW_ITEMS
export PIP_ITEMS

getflat() {
    for item in "${FLAT_DEFAULT[@]}"; do
        flatpak -y install "$item"
    done
    for item in "${FLAT_REMOVALS[@]}"; do
        flatpak -y uninstall "$item"
    done
}

getbrew() {
    for item in "${BREW_ITEMS[@]}"; do
        brew install "$item"
    done
}

showhelp() {
    echo -e "\nInstall software to the normal user namespace.

Usage: $0 <option>
Options:    --catbird     Install packages for Catbird Linux.
            --skywave     Install packages for Skywave Linux.
            --help  This help screen.\n"

}

getpip() {
    # create a Python virtual environment
    [ -d "$HOME/.local/venv" ] || mkdir "$HOME"/.local/venv
    uv venv "$HOME"/.local/venv
    # get Python packages
    source "$HOME"/.local/venv/bin/activate
    for item in "${PIP_ITEMS[@]}"; do
        uv pip install "$item"
    done
    deactivate
}

case "$1" in
"--catbird")
    FLAT_DEFAULT+=$FLAT_CATBIRD
    getflat
    getbrew
    getpip
    ;;
"--skywave")
    FLAT_DEFAULT+=$FLAT_SKYWAVE
    getflat
    getbrew
    getpip
    ;;
*)
    showhelp
    ;;
esac
