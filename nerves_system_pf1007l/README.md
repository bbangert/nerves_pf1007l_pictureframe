# NervesSystemPf1007l

Custom Nerves system for the Allwinner A33 (`sun8i-a33`) PF1007L 10.1" 800x1280 IPS Touchscreen Digital Photo Frame (`AEEZO` / `yhk_zr789_sq9365_101`).

## Hardware supported

- **SoC**: Allwinner A33 (4x Cortex-A7, VFPv4/NEON, 1 GiB DDR3, fixed discrete regulators / no PMIC)
- **Display**: 10.1" 800x1280 MIPI-DSI 4-lane panel (`jadard,sq9365-101` via mainline `sun4i-drm` + `sun6i-mipi-dsi`, `/dev/dri/card0` and `/dev/fb0`)
- **Backlight**: PWM0 (`PH0`) + backlight enable (`PH6`) via `pwm-backlight`
- **Touchscreen**: Silead GSL1680 (`gsl_m86_hd` on `i2c0` @ `0x40`, IRQ `PB5`, power `PH1`) via mainline `silead` driver (`/dev/input/event*`)
- **USB OTG Gadget**: `g_cdc` composite gadget on `musb-hdrc` providing USB Ethernet (`usb0`) and USB serial (`ttyGS0`)
- **Storage**: Boot from microSD (`mmc0` / `/dev/mmcblk0`), with internal 16 GB eMMC (`mmc2` / `/dev/mmcblk1`) preserved

## Graphics and web kiosk

The system includes a web kiosk, so an application can draw its UI as a web page:

- **GPU**: Mesa 26.1.8 with the `lima` Gallium driver for the Mali-400 (EGL, GBM, OpenGL ES).
- **Browser**: WPE WebKit 2.50.5 and Cog 0.18.5 using the DRM platform. Cog is installed at `/usr/bin/cog` and its default home page is `http://127.0.0.1:4000/`. WOFF2 web fonts and `shared-mime-info` are included.
- **udev**: Cog's DRM platform reads touch input through libinput, and Buildroot only allows that with a udev provider, so eudev is selected. `udevd` is not started at runtime; `nerves_uevent` maintains `/run/udev` for libinput.
- **Scenic**: Cairo, Pango, Fontconfig and DejaVu fonts are still included, so Scenic applications keep working.

`patches/wpewebkit/` backports WebKit commit [`4bfeff8c67ad`](https://github.com/WebKit/WebKit/commit/4bfeff8c67ad) so WPE WebKit 2.50.5 configures with host CMake 4.4. The `patches/` directory is listed in `BR2_GLOBAL_PATCH_DIR` and is part of the system checksum.

`BR2_ENABLE_DEBUG` is off. The target is stripped either way, and debug info makes the WebKit build and staging tree much larger.

A clean build of the system takes over an hour, about half an hour of it for WPE WebKit. The base root filesystem image (`images/rootfs.squashfs`) is about 93 MB, up from about 27 MB without the web kiosk; the root filesystem partition is 150 MiB.
