#!/usr/bin/env bash
set -euo pipefail

version=$(rpm -E %fedora)
rpmf="https://mirrors.rpmfusion.org"

sudo dnf install -y \
  "$rpmf/free/fedora/rpmfusion-free-release-$version.noarch.rpm" \
  "$rpmf/nonfree/fedora/rpmfusion-nonfree-release-$version.noarch.rpm"

sudo dnf upgrade --refresh -y

dnf repolist | grep rpmfusion
