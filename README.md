# android_device_mito_MITOT10

> ## ⚠️ UNTESTED WORK IN PROGRESS — WILL NOT BOOT YET
>
> Nothing in this tree has ever produced a booting Android 9 image on a
> Mito T10. It is a structurally complete device tree assembled from
> verified device data, but several hard blockers remain (see
> [Blockers](#blockers)). **Do not flash anything built from this tree onto
> a device you depend on.**

LineageOS 16.0 (Android 9 Pie) device tree for the **Mito T10**, a 2014
MediaTek MT6582 tablet.

## Device

| | |
|---|---|
| SoC | MediaTek **MT6582**, quad-core Cortex-A7 @ 1.3 GHz, ARMv7-A NEON |
| GPU | ARM **Mali-400 MP2** |
| RAM | 1 GB DDR3 |
| Storage | 8 GB eMMC |
| Display | 8" **1280x800** LVDS via **MT8193** bridge |
| Touch | Tangle M32-16 (`tangleM32_16`) |
| Camera | GC2145 (2 MP raw) + GC0328 (VGA YUV) |
| Shipped | Android 4.4.2 |
| Codename | `MITOT10`, board project `mr900` |

## What is verified, and what is not

Every value below was checked against something real, not assumed.

### Verified against the device or its firmware

| Item | Value | Source |
|---|---|---|
| `boot` offset / size | `0x1d80000` / `0x600000` | `MT6582_Android_scatter.txt` + `/proc/dumchar_info` |
| `recovery` offset / size | `0x2380000` / `0x600000` | same |
| `system` offset / size | `0x3d80000` / `0x40000000` (stock) | same |
| `cache` offset / size | `0x43d80000` / `0x20000000` | same |
| `userdata` offset / size | `0x63d80000` / `0x127e5bc00` | same |
| `fat` (internal sdcard) | `0x18bbdbc00` | same |
| kernel load address | `0x10008000` | stock `boot.img` header |
| ramdisk load address | `0x11000000` | stock `boot.img` header |
| tags address | `0x10000100` | stock `boot.img` header |
| MTK header magic | `88 16 88 58` | stock `boot.img` |
| `mmcblk0pN` mapping | p5=system p6=cache p7=data p8=fat | `mknod` + mount test on device |
| LCD density | `213` | stock `system.prop` |

### Verified against upstream sources

| Item | Source |
|---|---|
| `product_launched_with_l.mk` exists | `LineageOS/android_build` @ `lineage-16.0` |
| non-Treble vendor-in-`/system` layout | verified vendor blob makefile of an MT6582 peer device |
| gralloc blobs are **gralloc0**, not gralloc1 | symbol scan of `gralloc.mt6582.so` (0 occurrences of `gralloc1`) |

### Assumed — NOT verified

- `PRODUCT_SHIPPING_API_LEVEL := 21`. The device shipped API 19, but every
  custom ROM for it here targets an L-based bootloader. Unconfirmed.
- `ro.sf.lcd_density=213` is carried over from the KitKat stock ROM. It may
  look wrong on Pie; mdpi/xhdpi selection in `device.mk` is a guess.
- HAL package list. Modelled on the LG Magna (MT6582, LOS 16.0) device tree,
  not on an actual Mito build.
- `TW_THEME := landscape_mdpi` and the recovery flags are inherited from the
  existing (working) Mito TWRP v5 binary; the source-build path is untested.
- zram sizing in `twrp.fstab` (`268435456`) is a guess for 1 GB.

## Blockers

These are hard stops, ranked by how much they prevent a boot.

### 1. Kernel has no touch driver compiled in

The 3.10.108 kernel overlay this tree targets does not build any
touchscreen driver. In the base tree
`drivers/input/touchscreen/mediatek/Makefile`, every driver except
`tangleM32_16` has an `obj-y` guard; `tangleM32_16` has none. Until that
line exists, the panel will light up but the screen will not respond.

### 2. Kernel has no image sensor driver

`CONFIG_CUSTOM_KERNEL_IMGSENSOR=""`. Neither `gc2145_mipi_raw` nor
`gc0328_mipi_yuv` exists in the kernel tree. Camera will not work.

### 3. Kernel 3.10.108 has never been flashed to this device

The tree builds and produces a `zImage` that passes byte-for-byte payload
verification, but it has never been booted on hardware. The 3.4.67 stock
kernel is the only kernel proven to boot this tablet.

### 4. Panel is 1280x800 over an MT8193 LVDS bridge

The `mr906_hd_boe_lvds_mt8193` LCM driver exists, and the MT8193 I2C helper
(`multibridge/mt8193/mt8193_iic.c`) is present, but the bridge's LVDS output
and backlight path have not been validated. This is the most Mito-specific
part of the port and has no equivalent on any peer device.

### 5. Vendor blobs are not in this repo

See the companion `proprietary_vendor_mito` repo. The blobs must be
extracted from the device's own stock firmware. Third-party blobs from a
different MT6582 device will not work unmodified — MTK ties them to the
board's `cust_*` configuration.

## Repository layout

```
android_device_mito_MITOT10/
├── AndroidProducts.mk
├── BoardConfig.mk
├── device.mk
├── lineage_MITOT10.mk
├── mkbootimg.mk              MTK 512-byte header wrapper
├── system.prop
├── configs/egl.cfg           Mali-400 selection
├── sepolicy/mito.te          minimal, add only on observed denial
├── recovery/root/etc/twrp.fstab
└── prebuilt/kernel           NOT INCLUDED - see below
```

`prebuilt/kernel` is intentionally absent. Put a kernel you built from
[`kernel_mito_MITOT10_3.10.108`](https://github.com/gbrsaski20/kernel_mito_MITOT10_3.10.108)
there.

## Building

This tree is **not** in a buildable state yet (blockers 1–3). Once they are
resolved:

```bash
. build/envsetup.sh
lunch lineage_MITOT10-userdebug
mka bootimage
```

### Size budget

Both boot and recovery partitions are **6 MiB**. The kernel must be XZ
compressed or the image will not fit:

| Component | Typical | Fits 6 MiB? |
|---|---|---|
| XZ kernel `zImage` | ~3.4 MiB | yes |
| ramdisk (gzip) | ~2.7 MiB | yes |
| MTK headers | 1 KiB | — |
| **total** | **~6.1 MiB** | **very tight** |

If `mka` reports an oversized image, the ramdisk is the thing to shrink.

## Reference material

Built with reference to:

- `xcore995/android_device_lg_my90ds` branches `lineage-16.0` and `twrp-9.0`
  — LG Magna H502, the closest known MT6582 device running LineageOS 16.0
- `xcore995/android_vendor_lg_my90ds` — MT6582 blob layout for Oreo
- `DeVviL/android_kernel_mediatek_giraffe` — the 3.10.108 kernel base

None of those device trees can be used as-is: load addresses, partition
sizes, panel, touch controller and camera sensors all differ.

## License

The makefiles and configuration written here are Apache 2.0. No proprietary
MediaTek or MITO blobs are included.
