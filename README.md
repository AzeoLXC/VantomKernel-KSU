# VantomKernel for Redmi Note 10 Pro (`sweet`)

A PixelOS Android 17 kernel for `sweet`, built in four variants:
`17` or `17qpr2`, each with **KSU** or **noKSU**.

> [!WARNING]
> Only for Redmi Note 10 Pro (`sweet`) running PixelOS Android 17.
> Do not flash on MIUI/HyperOS, another Android release, or another
> phone. Back up your boot image before flashing.

## Choose your build

Download from [Releases](https://github.com/AzeoLXC/openela-VantomKernel-KSU/releases).
File names look like this:

```text
VantomKernel-sweet-17-KSU-YYMMDD_HHMM.zip
VantomKernel-sweet-17-noKSU-YYMMDD_HHMM.zip
VantomKernel-sweet-17qpr2-KSU-YYMMDD_HHMM.zip
VantomKernel-sweet-17qpr2-noKSU-YYMMDD_HHMM.zip
```

- **`17`** is for PixelOS `seventeen`; **`17qpr2`** is for
  PixelOS `seventeen-qpr2`. Match your ROM branch.
- **`KSU`** includes BakaSU root, SUSFS, NoMount, the LN8000
  charge-pump driver, and this repo's tuning.
- **`noKSU`** is the original PixelOS kernel source and defconfig:
  no root, no SUSFS, no NoMount, no metamodule support, and no
  patches or config changes from this repo.

The installer checks the `sweet` codename, but it cannot verify your
ROM branch or root choice. Double-check both before flashing.

## KSU build

[BakaSU](https://github.com/Baka-SU/BakaSU) provides kernel root,
per-app profiles, and metamodule support. SUSFS adds path and mount
hiding, kstat, uname and cmdline spoofing, sus map, and open
redirect. [NoMount](https://github.com/maxsteeel/nomount) is built
into the kernel for mount-free file redirection.

These are capabilities, not a guarantee that every app or integrity
check will pass. Results depend on manager settings, modules, and
how each app checks.

The ZIP contains the kernel only. After flashing, install the
[BakaSU Manager](https://github.com/Baka-SU/BakaSU/releases) matching
the version in the release notes. The NoMount metamodule is optional,
separate, and installed through BakaSU Manager.

## Fast charging

`sweet` units ship with either a TI BQ2597x or a LionSemi LN8000
charge-pump chip. PixelOS source only carries the BQ2597x driver, so
LN8000 units can get connect-and-drop fast charging on the original
kernel.

The **KSU** build includes both drivers. The **noKSU** build stays
original, so it keeps upstream charging behavior.

## Install

1. Back up your current boot image.
2. Download the matching ZIP and verify its SHA-256 against the
   release notes.
3. Flash it from a compatible custom recovery, then reboot.
4. KSU only: install the matching BakaSU Manager and confirm root.
   Install the NoMount metamodule only if you plan to use it.

The installer replaces the kernel inside your existing boot image.
It does not wipe data and does not install a ROM, vendor image,
recovery, or manager app. Updating works the same way: flash the new
matching ZIP and recheck manager compatibility for KSU builds.

## Troubleshooting

- **Phone won't boot:** restore the backed-up boot image from
  recovery or fastboot.
- **Root is missing:** confirm you flashed a `KSU` ZIP and that the
  manager version matches the release notes.
- **A module misbehaves:** disable it in BakaSU Manager, reboot, and
  test again before blaming the kernel.
- **Fast charging drops on noKSU:** expected on LN8000 units; use the
  KSU build if you need the added LN8000 driver.

## Releases

Builds run weekly and can also be started manually. Each release
contains all four ZIPs, SHA-256 checksums, kernel source commits,
component versions and dependency heads for KSU builds, and compact
install notes.

## Credits

- [PixelOS kernel source](https://github.com/PixelOS-Devices/android_kernel_xiaomi_sm6150)
- [BakaSU](https://github.com/Baka-SU/BakaSU)
- [NonGKI Kernel Build](https://github.com/JackA1ltman/NonGKI_Kernel_Build_2nd)
  for the SUSFS backport and inline hooks
- [NoMount](https://github.com/maxsteeel/nomount)
- [AnyKernel3](https://github.com/osm0sis/AnyKernel3)
- [ZyCromerZ Clang](https://github.com/ZyCromerZ/Clang)
