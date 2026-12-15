# NervesSystemPf1007l

Custom Nerves system for the Allwinner A33 (`sun8i-a33`) PF1007L 10.1" 800x1280 IPS Touchscreen Digital Photo Frame (`AEEZO` / `yhk_zr789_sq9365_101`).

## Hardware supported

- **SoC**: Allwinner A33 (4x Cortex-A7, VFPv4/NEON, 1 GiB DDR3, fixed discrete regulators / no PMIC)
- **Display**: 10.1" 800x1280 MIPI-DSI 4-lane panel (`jadard,sq9365-101` via mainline `sun4i-drm` + `sun6i-mipi-dsi`, `/dev/dri/card0` and `/dev/fb0`)
- **Backlight**: PWM0 (`PH0`) + backlight enable (`PH6`) via `pwm-backlight`
- **Touchscreen**: Silead GSL1680 (`gsl_m86_hd` on `i2c0` @ `0x40`, IRQ `PB5`, power `PH1`) via mainline `silead` driver (`/dev/input/event*`)
- **USB OTG Gadget**: `g_cdc` composite gadget on `musb-hdrc` providing USB Ethernet (`usb0`) and USB serial (`ttyGS0`)
- **Storage**: Boot from microSD (`mmc0` / `/dev/mmcblk0`), with internal 16 GB eMMC (`mmc2` / `/dev/mmcblk1`) preserved

## Graphics

- **GPU**: Mesa with the `lima` Gallium driver for the Mali-400 (EGL, GBM, OpenGL ES 2). The GPU and the display controller are separate DRM devices, so look for the card that has a connector in `/sys/class/drm` rather than assuming `card0`.
- **Power**: AXP223 PMIC on RSB. It feeds the panel (`dc1sw`, `eldo3`), the touchscreen (`ldo_io1`) and Wi-Fi (`dldo1`, `dldo2`), which are off after a cold start until the kernel turns them on.
- **Scanout memory**: the CMA pool is 64 MiB (`CONFIG_CMA_SIZE_MBYTES`), enough for a triple-buffered 800x1280 display next to the fbdev console.
- **Scenic**: Cairo, Pango, Fontconfig and DejaVu fonts are included for Scenic applications.

This branch leaves out the web kiosk (WPE WebKit, Cog and eudev) that upstream includes; it is for applications that draw with OpenGL ES or Cairo themselves. `patches/wpewebkit/` is unused here and kept to make merging from upstream easy.

`BR2_ENABLE_DEBUG` is off. The target is stripped either way.
