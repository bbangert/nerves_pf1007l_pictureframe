# Nerves for the PF1007L photo frame

A [Nerves](https://nerves-project.org/) system for the PF1007L, a 10.1"
digital photo frame with a touchscreen, sold under several names
([one of them](https://www.amazon.de/dp/B0GDFBNPHX)). It replaces the stock
Android with your own Elixir firmware, from a microSD card or installed on
the frame's internal storage.

Everything in the frame that we know of works with the kernel's own drivers,
or one built with the system: screen and GPU, touch, dimmable backlight,
light sensor, accelerometer, Wi-Fi, Bluetooth Low Energy, speaker, H.264
decoding and USB.

It's made for [Picture Rail](https://github.com/bbangert/picture_rail), a
photo frame and Home Assistant dashboard, but nothing in it is tied to that
app.

## What's here

| | |
|---|---|
| [`nerves_system_pf1007l/`](nerves_system_pf1007l) | The Nerves system: Linux 6.18, U-Boot 2026.07 and the drivers. [Its README](nerves_system_pf1007l/README.md) has the details: devices, touch panels, installing on the internal storage, updates |
| [`pf1007l_scenic/`](pf1007l_scenic), [`justfile`](justfile), [`docs/`](docs) | The [Scenic](https://github.com/ScenicFramework/scenic) app this repository started with, and its tasks. [It doesn't run on the current system](#the-scenic-app) |

## Using it

### With Picture Rail

Clone both repositories next to each other and follow
[Picture Rail's README](https://github.com/bbangert/picture_rail#readme).

### In your own project

There are no prebuilt releases, so point at the directory and have Nerves
build it:

```elixir
{:nerves_system_pf1007l,
 path: "../nerves_pf1007l_pictureframe/nerves_system_pf1007l",
 runtime: false,
 targets: :pf1007l,
 nerves: [compile: true]}
```

Then, with a microSD card in your computer:

```bash
export MIX_TARGET=pf1007l
mix deps.get
mix firmware
mix burn
```

The first build compiles the whole system with Buildroot, on Linux, and needs
[what Nerves needs to build a system](https://hexdocs.pm/nerves/customizing-systems.html).
Later ones reuse it until something in `nerves_system_pf1007l` changes.

Put the card in the frame and power it on. The frame tries the card before its
internal storage, so this leaves Android alone: take the card out and it
starts as before. To do without the card, see
[Installing on the internal storage](nerves_system_pf1007l/README.md#installing-on-the-internal-storage),
which erases Android.

Over USB the frame is a network device (`usb0`) and a serial port. How you
reach it over either, and over Wi-Fi, is up to your app's network settings.

## The hardware

| Part | | Connected to |
|---|---|---|
| Processor | Allwinner A33, four Cortex-A7, 1 GiB of RAM | |
| Power | AXP223, which also powers the panel, touchscreen and Wi-Fi | RSB |
| Screen | 800x1280 IPS, YHK SQ9365-101 (Jadard JD9365DA) | MIPI DSI, four lanes; reset `PH7` |
| Backlight | PWM | PWM0 (`PH0`), enable `PH6` |
| Touch | Silead GSL1680, with one of two touch panels | I2C0, `0x40`; interrupt `PB5`, power `PH1` |
| Accelerometer | Silan SC7A20 | I2C1, `0x19`; interrupt `PB6` |
| Light sensor | behind the hole by the top left corner | LRADC |
| Wi-Fi, Bluetooth | AIC8800DC | SDIO on MMC1, UART1; enable `PL2` |
| Speaker | amplifier on the A33's codec | enable `PH9` |
| Storage | microSD slot, 16 GB eMMC | MMC0, MMC2 |
| USB | device only | USB0 |

Earlier versions of this page said the frame has no power management chip,
that its processor has to stay at 408 MHz, and that its Wi-Fi is a Realtek
RTL8723DS. None of that is so.

## The Scenic app

`pf1007l_scenic` is an interactive Scenic demo that draws to the framebuffer.
It sets up the screen with its own helper, `pf1007l-dsi-init`, and has Wi-Fi
modules for Linux 6.12. The current system has its own drivers for both, so
the app needs porting before it runs here. It's kept for reference.

To run it, use
[chgeuer's repository](https://github.com/chgeuer/nerves_pf1007l_pictureframe),
or the last version here of the system it was written for:

```bash
git checkout 8e03d68
```

## Credits

This is a fork of
[chgeuer/nerves_pf1007l_pictureframe](https://github.com/chgeuer/nerves_pf1007l_pictureframe),
where it started. Most of the kernel, boot loader
and driver work is Christophe De Troyer's, from
[nerves_system_pf1007l](https://pushin.eu/m1dnight/nerves_system_pf1007l).
The licences of the parts with their own are in
[`nerves_system_pf1007l/LICENSES`](nerves_system_pf1007l/LICENSES).
