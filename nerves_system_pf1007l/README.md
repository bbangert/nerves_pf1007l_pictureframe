# nerves_system_pf1007l

Nerves system for the PF1007L, a 10.1" photo frame: Allwinner A33 (four
Cortex-A7, 1 GiB of RAM), AXP223 power management chip, 800x1280
touchscreen. It starts from the microSD slot, and leaves the internal storage with
the stock Android alone unless you [install it there](#installing-on-the-internal-storage).

This branch is for [Picture Rail](https://github.com/bbangert/picture_rail).
The kernel, boot loader and driver work is from Christophe De Troyer's
[nerves_system_pf1007l](https://pushin.eu/m1dnight/nerves_system_pf1007l)
(`patches/`, `package/aic8800/`, `linux/linux.fragment`; licences in
`LICENSES/`), on top of chgeuer's system, which this repository is a fork of.
The sample app `pf1007l_scenic` is for the system on `main`: it needs two
helpers (`pf1007l-dsi-init`, `pf1007l-accel`) that the kernel's drivers
replace here.

| | |
|---|---|
| Kernel | 6.18.68: `sunxi_defconfig`, `linux/linux.fragment` and `patches/linux` |
| Boot loader | U-Boot 2026.07 (`patches/uboot`) |
| CPU | 120 to 1200 MHz, with thermal throttling |
| Screen | `sun4i-drm`, Mesa `lima` for OpenGL ES 2. The screen and the GPU are separate DRM devices: look for the one with a connector in `/sys/class/drm` |
| Backlight | `/sys/class/backlight/backlight`, 0 to 255 |
| Touch | `silead`, which [detects the touch panel](#touch-panels) (`patches/linux/0006`) |
| Accelerometer | `sc7a20` in `/sys/bus/iio/devices` |
| Light sensor | `sun4i-lradc` in `/sys/bus/iio/devices`, `in_voltage0_raw` from 0 (dark) to 63, behind the hole by the top left corner |
| Wi-Fi | AIC8800DC. It has no MAC address of its own; `pf1007l-hw-init` gives it one made from the eMMC's serial number |
| Bluetooth | Low Energy only, on `/dev/ttyS1`: `hciattach -n -s 1500000 /dev/ttyS1 any 1500000 flow` once `wlan0` is there, then BlueZ |
| Sound | a speaker, no microphone (ALSA) |
| Video | `cedrus` decodes H.264, MPEG-2 and VP8, through GStreamer's `v4l2codecs` |
| USB | network and serial port (`usb0`, `ttyGS0`); the kernel logs to the serial port |

## The clock

The A33's per-core timers step backwards when the CPU changes speed, and the
Erlang VM stops when time does. The kernel command line has
`clocksource=timer` for that reason.

## Touch panels

The screen is the same on every frame seen so far, but the touch panel in
front of it isn't: one senses on 15 by 10 lines (firmware set up for
1024x600), another on 13 by 10 (800x480). Each needs its own firmware and
calibration, the controller is the same GSL1680 with the same ID, and stock
Android doesn't detect them: the factory makes an image for each.

The driver tries the firmwares in turn. A running one calibrates every line
it's set up for, and lines that aren't connected end up next to zero: on a
15x10 panel its own firmware finds none of those, and the other at least 6. The kernel
log says what it found. This was measured on a 15x10 panel only; a 13x10 one
should show it the other way round.

To choose by hand, put `panel-15x10` or `panel-13x10` in `/root/touch-panel`
and restart. Another panel needs its firmware in
`rootfs_overlay/lib/firmware/silead` and a child node of `&touchscreen` in
the device tree.

## Installing on the internal storage

This erases stock Android. Back up the eMMC first (`/dev/mmcblk2`, and
`/dev/mmcblk2boot0`, which has a second copy of its boot loader).

With the frame running from the microSD card, copy a firmware file to it and
run, as root:

    pf1007l-emmc-install --erase-emmc picture_rail.fw

It writes the firmware, copies the settings from the card, and clears the
stock boot loader from the eMMC's boot area, which the chip would start
instead. Then power off, take the card out and power on. Updates work as
before, on whichever storage the frame runs from.

The chip tries the microSD card first, so a card with this system always
starts the frame, whatever is on the eMMC. From there the backup can be
written back to put Android back.

## Firmware updates

Each of the two firmware slots holds its own kernel and device tree (in
`/boot`). An update that crashes or never gets validated is undone at the
next start, the kernel included.

Updates don't touch the boot loader. Cards written before U-Boot 2026.07
keep the older one, and run this system fine: the kernel lifts the AXP223's
USB current limit as the newer U-Boot does (`patches/linux/0004`), only a few
seconds later.
