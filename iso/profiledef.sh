#!/usr/bin/env bash
# shellcheck disable=SC2034
# Perfil ArchISO de BarcoOS.

iso_name="barcoos"
iso_label="BARCOOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="BarcoOS Project"
iso_application="BarcoOS Live Installer"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="barco"
arch="x86_64"
build_date="$(date -u --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y-%m-%dT%H:%M:%SZ)"

bootmodes=('bios.syslinux' 'uefi.grub')

pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')

file_permissions=(
  ["/etc/shadow"]="0:0:400"
  ["/etc/gshadow"]="0:0:400"
  ["/root"]="0:0:750"
  ["/root/.bash_profile"]="0:0:755"
  ["/root/.xinitrc"]="0:0:755"
  ["/usr/local/bin/barco-live-installer"]="0:0:755"
  ["/usr/local/bin/barco-target-setup"]="0:0:755"
  ["/usr/local/bin/barco-network"]="0:0:755"
)
