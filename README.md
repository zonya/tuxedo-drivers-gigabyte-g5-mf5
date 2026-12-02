# GIGABYTE G5 MF5 keyboard backlight on Linux (TUXEDO drivers + Control Center)

**TL;DR: the TUXEDO drivers (`tuxedo-drivers`) and TUXEDO Control Center (TCC)
work on the GIGABYTE G5 MF5.** This tiny patch is all that is needed to
get the RGB keyboard backlight (colour, brightness, effects) working on Linux
(Ubuntu, Pop!_OS, Debian and derivatives).

Symptoms this fixes:

- Keyboard backlight / RGB not working on GIGABYTE G5 MF5 under Linux
- TUXEDO Control Center: no keyboard lighting tab or controls
- `tccd`: `LightingListener: detectKeyboard: No keyboard detected` /
  `initKeyboard: Failed to detect keyboard paths`
- `tuxedo_keyboard`, `clevo_wmi`, `clevo_acpi` fail to load with "No such device"
- No `kbd_backlight` entry in `/sys/class/leds`
- Backlight stops working after a `tuxedo-drivers` upgrade (the patch gets overwritten)

## Background

The GIGABYTE G5 MF5 is a Clevo/Uniwill barebone. Its ACPI device `CLV0001` is
present and the `clevo_acpi` / `clevo_keyboard` path drives the RGB keyboard
backlight correctly, but `tuxedo_is_compatible()` in
[tuxedo-drivers](https://gitlab.com/tuxedocomputers/development/packages/tuxedo-drivers)
only accepts machines whose DMI strings contain "TUXEDO". Every module then
refuses to bind with `-ENODEV`, `/sys/class/leds` has no keyboard backlight,
and TUXEDO Control Center logs `LightingListener: No keyboard detected`.

This patch adds `GIGABYTE` / `G5 MF5` to the compatibility table.

> Unofficial and unaffiliated with TUXEDO Computers or GIGABYTE. Tested only on
> a G5 MF5 (BIOS FD12) running tuxedo-drivers 4.25.0 on Pop!_OS (kernel 7.1).
> Use at your own risk. Reports from other G5 variants (MF, KF, ME ...) are welcome via issues. Other G5 variants may need a different DMI match.

## Install

Requires `tuxedo-drivers` installed via DKMS.

```bash
git clone https://github.com/zonya/tuxedo-drivers-gigabyte-g5-mf5
cd tuxedo-drivers-gigabyte-g5-mf5
./install-hook.sh   # patch now + re-patch automatically after apt upgrades
sudo reboot
```

One-off, without the apt hook: `./apply-patch.sh`.

Check: `ls /sys/class/leds | grep kbd` should show `rgb:kbd_backlight`.

## Why a hook?

A `tuxedo-drivers` package upgrade replaces `/usr/src/tuxedo-drivers-<ver>`
with pristine sources, silently dropping the patch. The hook runs after every
dpkg operation, re-applies the patch if missing and rebuilds the DKMS modules
for all installed kernels.

## License

GPL-2.0-or-later, same as tuxedo-drivers.

## Support

If this saved you some time, you can [buy me a coffee on Ko-fi](https://ko-fi.com/zonya2026).
