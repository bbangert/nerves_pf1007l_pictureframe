# nerves_system_pf1007l

Nerves system for the PF1007L, a 10.1" photo frame: Allwinner A33 (four
Cortex-A7, 1 GiB of RAM), AXP223 power management chip, 800x1280
touchscreen. It starts from the microSD slot, and the internal storage with
the stock Android is left alone.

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
| Touch | `silead`. Frames come with different touch panels, each needing its own firmware and device tree settings: this has those for the 1024x600 one (see `patches/linux/0005`) |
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

## Firmware updates

Each of the two firmware slots holds its own kernel and device tree (in
`/boot`). An update that crashes or never gets validated is undone at the
next start, the kernel included.

Updates don't touch the boot loader. Cards written before U-Boot 2026.07
keep the older one, and run this system fine: the kernel lifts the AXP223's
USB current limit as the newer U-Boot does (`patches/linux/0004`), only a few
seconds later.
