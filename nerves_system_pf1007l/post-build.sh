#!/bin/sh
set -e

# U-Boot loads the kernel from inside the rootfs, so each firmware slot has its
# own (see uboot/uboot.env).
mkdir -p "$TARGET_DIR/boot"
cp -f "$BINARIES_DIR/sun8i-a33-pf1007l.dtb" "$BINARIES_DIR/zImage" "$TARGET_DIR/boot/"

mkdir -p "$TARGET_DIR/usr/share/fwup"
"$HOST_DIR/usr/bin/fwup" -c -f "$NERVES_DEFCONFIG_DIR/fwup-ops.conf" -o "$TARGET_DIR/usr/share/fwup/ops.fw"
ln -sf ops.fw "$TARGET_DIR/usr/share/fwup/revert.fw"

# BlueZ keeps its pairings in /var/lib on the read-only rootfs: send them to
# the data partition.
rm -rf "$TARGET_DIR/var/lib/bluetooth"
mkdir -p "$TARGET_DIR/var/lib"
ln -s /data/bluetooth "$TARGET_DIR/var/lib/bluetooth"

# The Wi-Fi and touch drivers' options depend on the board: pf1007l-hw-init writes them.
mkdir -p "$TARGET_DIR/etc/modprobe.d"
ln -sf /run/aic8800.conf "$TARGET_DIR/etc/modprobe.d/aic8800.conf"
ln -sf /run/silead.conf "$TARGET_DIR/etc/modprobe.d/silead.conf"

cp -rf "$NERVES_DEFCONFIG_DIR/fwup_include" "$BINARIES_DIR"
