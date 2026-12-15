#
# WARNING: UNTESTED WORK IN PROGRESS
#
# This device tree has never produced a booting ROM. See README.md for the
# exact verification status of every value used here. Do not flash anything
# built from this tree onto a device you rely on.
#

LOCAL_PATH := device/mito/MITOT10

# Bootloader
TARGET_NO_BOOTLOADER := true
TARGET_BOOTLOADER_BOARD_NAME := MITO_T10

# Platform
TARGET_BOARD_PLATFORM := mt6582
MTK_BOARD_PLATFORMS := mt6582

# Architecture
TARGET_ARCH := arm
TARGET_ARCH_VARIANT := armv7-a-neon
TARGET_ARCH_VARIANT_CPU := cortex-a7
TARGET_CPU_ABI := armeabi-v7a
TARGET_CPU_ABI2 := armeabi
TARGET_CPU_VARIANT := cortex-a7
TARGET_CPU_SMP := true

# Storage allocations
# Verified from MT6582_Android_scatter.txt (stock firmware 20141118) and from
# /proc/dumchar_info on the device:
#   boot     0x1d80000  0x600000
#   recovery 0x2380000  0x600000
#   android  0x3d80000  0x40000000 (stock 1024 MiB)
#   cache    0x43d80000 0x20000000 (512 MiB)
#   usrdata  0x63d80000 0x127e5bc00
# Partition sizes, taken from MT6582_Android_scatter_MITO_T10_1920M_system.txt
# (the "1920M system" repartition layout this device actually runs):
#   ANDROID  0x78000000 = 2013265920 = 1920 MiB
#   CACHE    0x07e00000 =  132120576 =  126 MiB
#   USRDATA  0x40000000 = 1073741824 = 1024 MiB
#
# These were previously 1024 MiB / 512 MiB / 4734 MiB, which matched no
# layout this device has: a system image built for 1024 MiB fits the real
# 1920 MiB partition fine, but a cache image built for 512 MiB is larger than
# the real 126 MiB partition and userdata would have been sized 4.6x too big.
BOARD_BOOTIMAGE_PARTITION_SIZE := 6291456
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 6291456
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2013265920
BOARD_USERDATAIMAGE_PARTITION_SIZE := 1073741824
BOARD_CACHEIMAGE_PARTITION_SIZE := 132120576
BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_FLASH_BLOCK_SIZE := 131072

# Kernel
# xcore-style MTK header is added by mkbootimg.mk. Load addresses verified
# against the stock boot.img header (kaddr 0x10008000, raddr 0x11000000).
TARGET_PREBUILT_KERNEL := device/mito/MITOT10/prebuilt/kernel
BOARD_KERNEL_CMDLINE :=
BOARD_CUSTOM_BOOTIMG_MK := device/mito/MITOT10/mkbootimg.mk
BOARD_MKBOOTIMG_ARGS := --pagesize 2048 --base 0x10000000 \
    --kernel_offset 0x00008000 --ramdisk_offset 0x01000000 \
    --second_offset 0x00f00000 --tags_offset 0x00000100

# Product identity
PRODUCT_SHIPPING_API_LEVEL := 21

# Non-Treble: vendor lives inside /system/vendor
TARGET_USES_NON_TREBLE_CAMERA := true
TARGET_HAS_LEGACY_CAMERA_HAL1 := true

# Graphics: Mali-400 MP2 on MT6582. Pie needs gralloc1, but every MT6582 blob
# in existence is gralloc0 (verified on the LG Magna blob: zero `gralloc1`
# symbols). The AOSP allocator@2.0/mapper@2.0 shims plus MTK libgralloc_extra
# bridge it.
TARGET_ADDITIONAL_GRALLOC_10_USAGE_BITS := 0x00400000U
BOARD_EGL_CFG := device/mito/MITOT10/configs/egl.cfg

# Memory: 1 GB device, low_ram enabled in product makefile
MALLOC_SVELTE := true

# Media
TARGET_OMX_LEGACY_RESCALING := true
TARGET_RUNNING_WITHOUT_SYNC_FRAMEWORK := true

# USB
TARGET_USE_CUSTOM_LUN_FILE_PATH := /sys/devices/platform/mt_usb/musb-hdrc.0/gadget/lun0/file

# Images
TARGET_USERIMAGES_USE_EXT4 := true

# SELinux
BOARD_SEPOLICY_DIRS += device/mito/MITOT10/sepolicy

# Recovery (so `mka recoveryimage` produces something usable for testing)
TARGET_RECOVERY_FSTAB := device/mito/MITOT10/recovery/root/etc/twrp.fstab
RECOVERY_GRAPHICS_USE_LINELENGTH := true
BOARD_HAS_NO_MISC_PARTITION := false
BOARD_USES_MMCUTILS := true
BOARD_SUPPRESS_SECURE_ERASE := true
TW_THEME := landscape_mdpi
TW_MAX_BRIGHTNESS := 255
TW_DEFAULT_BRIGHTNESS := 80
RECOVERY_SDCARD_ON_DATA := true
TW_INTERNAL_STORAGE_PATH := "/data/media"
TW_INTERNAL_STORAGE_MOUNT_POINT := "data"
TW_EXTERNAL_STORAGE_PATH := "/external_sd"
TW_EXTERNAL_STORAGE_MOUNT_POINT := "external_sd"
TW_DEFAULT_EXTERNAL_STORAGE := true
TW_NO_REBOOT_BOOTLOADER := true
TW_INCLUDE_CRYPTO := true
TW_CRYPTO_FS_TYPE := "ext4"
TW_CRYPTO_MNT_POINT := "/data"
TW_CRYPTO_FS_OPTIONS := "nosuid,nodev,noatime,discard,noauto_da_alloc,data=ordered"
TW_BRIGHTNESS_PATH := /sys/class/leds/lcd-backlight/brightness
TW_CUSTOM_CPU_TEMP_PATH := /sys/devices/virtual/thermal/thermal_zone1/temp
TW_USE_MODEL_HARDWARE_ID_FOR_DEVICE_ID := true
TW_EXCLUDE_MTP := true
TW_EXCLUDE_SUPERSU := true
