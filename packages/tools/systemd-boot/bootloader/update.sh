#!/bin/sh

# SPDX-License-Identifier: GPL-2.0-or-later
# Copyright (C) 2026-present Team LibreELEC (https://libreelec.tv)

[ -z "${BOOT_ROOT}" ] && BOOT_ROOT="/flash"

# mount ${BOOT_ROOT} r/w
  mount -o remount,rw ${BOOT_ROOT}

# update systemd-boot
  for efi in ${SYSTEM_ROOT}/usr/share/bootloader/systemd-boot*.efi; do
    [ -f "${efi}" ] || continue
    arch=$(basename ${efi} .efi | sed -e "s/^systemd-boot//" | tr a-z A-Z)
    if [ -f ${BOOT_ROOT}/EFI/BOOT/BOOT${arch}.EFI ]; then
      echo "*** updating systemd-boot: EFI/BOOT/BOOT${arch}.EFI ..."
      cp -p ${efi} ${BOOT_ROOT}/EFI/BOOT/BOOT${arch}.EFI
    fi
  done

# update Device Tree Blobs
  for all_dtb in ${BOOT_ROOT}/*.dtb; do
    [ -f "${all_dtb}" ] || continue
    dtb=$(basename ${all_dtb})
    if [ -f ${SYSTEM_ROOT}/usr/share/bootloader/${dtb} ]; then
      echo "*** updating Device Tree Blob: ${dtb} ..."
      cp -p ${SYSTEM_ROOT}/usr/share/bootloader/${dtb} ${BOOT_ROOT}
    fi
  done

# mount ${BOOT_ROOT} r/o
  sync
  mount -o remount,ro ${BOOT_ROOT}
