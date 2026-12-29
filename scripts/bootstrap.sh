#!/usr/bin/env bash

set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Este script precisa de root. Execute com: sudo bash $0" >&2; exit 1; }

step() { printf '\n==> %s\n' "$1"; }

step "Configurando o DNF..."
dnf install -y dnf5-plugins
dnf config-manager setopt max_parallel_downloads=8 fastestmirror=True

step "Atualizando os metadados dos repositórios e os pacotes do sistema..."
dnf upgrade --refresh -y

step "Removendo pacotes inúteis..."
dnf remove -y yelp malcontent-control

step "Removendo arquivos sem uso..."
user_home=$(getent passwd "${SUDO_USER:-root}" | cut -d: -f6)

if [[ -d "$user_home/.config/yelp" ]]; then
    rm -rf -- "$user_home/.config/yelp"
fi

step "Removendo extensões desnecessárias do GNOME..."
dnf remove -y \
    gnome-shell-extension-appindicator \
    gnome-shell-extension-apps-menu \
    gnome-shell-extension-background-logo \
    gnome-shell-extension-launch-new-instance \
    gnome-shell-extension-places-menu \
    gnome-shell-extension-window-list

step "Habilitando os repositórios RPM Fusion..."
url=https://mirrors.rpmfusion.org
version=$(rpm -E %fedora)
dnf install -y "$url"/{free/fedora/rpmfusion-free,nonfree/fedora/rpmfusion-nonfree}-release-"$version".noarch.rpm
dnf install -y rpmfusion-{free,nonfree}-appstream-data

step "Instalando os codecs multimídia..."
dnf install -y ffmpeg --allowerasing
dnf group install -y multimedia --setopt=install_weak_deps=False --exclude=PackageKit-gstreamer-plugin

if grep -qs 0x1002 /sys/class/drm/card*/device/vendor; then
    dnf install -y mesa-va-drivers-freeworld
fi

step "Configurando o Flathub e o suporte a AppImage..."
dnf install -y flatpak fuse-libs
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
flatpak remote-modify --enable flathub

step "Concluído. Reinicie o computador."
