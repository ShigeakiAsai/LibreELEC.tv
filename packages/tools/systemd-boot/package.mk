# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present Team LibreELEC (https://libreelec.tv)

PKG_NAME="systemd-boot"
PKG_VERSION="262.2"
PKG_SHA256="116432ee9dce9bfef4c7da7963c6de41899ab44197f2876ee99545707a5c7c1f"
PKG_ARCH="aarch64 x86_64"
PKG_LICENSE="LGPL-2.1-or-later"
PKG_SITE="https://systemd.io/BOOT/"
PKG_URL="https://github.com/systemd/systemd/archive/v${PKG_VERSION}.tar.gz"
PKG_DEPENDS_TARGET="toolchain meson:host ninja:host Jinja2:host pyelftools:host"
PKG_LONGDESC="systemd-boot UEFI boot manager, built from the systemd sources."
PKG_TOOLCHAIN="meson"
# EFI binaries are linked with -static-pie, which gold does not support
PKG_BUILD_FLAGS="+bfd"

case "${TARGET_ARCH}" in
  aarch64) EFI_ARCH="aa64" ;;
  x86_64) EFI_ARCH="x64" ;;
esac

# Only the boot loader is built; disable everything else that would pull in
# target libraries during configure.
PKG_MESON_OPTS_TARGET="-Defi=true \
                       -Dbootloader=enabled \
                       -Dtests=false \
                       -Dman=disabled \
                       -Dhtml=disabled \
                       -Dseccomp=disabled \
                       -Dselinux=disabled \
                       -Dapparmor=disabled \
                       -Dpolkit=disabled \
                       -Dacl=disabled \
                       -Daudit=disabled \
                       -Dblkid=disabled \
                       -Dfdisk=disabled \
                       -Dkmod=disabled \
                       -Dpam=disabled \
                       -Dpwquality=disabled \
                       -Dmicrohttpd=disabled \
                       -Dlibcryptsetup=disabled \
                       -Dlibcurl=disabled \
                       -Dlibidn2=disabled \
                       -Dqrencode=disabled \
                       -Dgcrypt=disabled \
                       -Dgnutls=disabled \
                       -Dopenssl=disabled \
                       -Dp11kit=disabled \
                       -Delfutils=disabled \
                       -Dzlib=disabled \
                       -Dbzip2=disabled \
                       -Dxz=disabled \
                       -Dlz4=disabled \
                       -Dzstd=disabled \
                       -Dxkbcommon=disabled \
                       -Dpcre2=disabled \
                       -Dglib=disabled \
                       -Ddbus=disabled \
                       -Dimportd=disabled \
                       -Dremote=disabled \
                       -Drepart=disabled \
                       -Dhomed=disabled \
                       -Dnss-mymachines=disabled \
                       -Dnss-resolve=disabled \
                       -Dtpm=false \
                       -Dbashcompletiondir=no \
                       -Dzshcompletiondir=no"

PKG_MAKE_OPTS_TARGET="src/boot/systemd-boot${EFI_ARCH}.efi"

pre_configure_target() {
  export LC_ALL=en_US.UTF-8
}

makeinstall_target() {
  mkdir -p ${INSTALL}/usr/share/bootloader
    cp -av src/boot/systemd-boot${EFI_ARCH}.efi ${INSTALL}/usr/share/bootloader

  find_file_path bootloader/update.sh && cp -av ${FOUND_PATH} ${INSTALL}/usr/share/bootloader
}
