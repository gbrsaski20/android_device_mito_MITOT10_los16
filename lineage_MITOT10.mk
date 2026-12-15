#
# WARNING: UNTESTED WORK IN PROGRESS - see README.md
#

# Inherit device configuration
$(call inherit-product, device/mito/MITOT10/device.mk)

# Vendor blobs, extracted from the device's own stock firmware. Without this
# the ROM builds but has no gralloc, no hwcomposer, no camera, no audio and
# no radio — it would boot to a black screen.
$(call inherit-product, vendor/mito/MITOT10/mito-vendor.mk)

# Screen: 8" 1280x800
TARGET_SCREEN_HEIGHT := 800
TARGET_SCREEN_WIDTH := 1280

# Dalvik heap for a 1 GB device
$(call inherit-product, frameworks/native/build/phone-xhdpi-1024-dalvik-heap.mk)

# Inherit common LineageOS phone configuration.
#
# common_full_phone pulls in the full app set plus LiveDisplay, AOD and other
# extras. This device has a 1920 MiB system partition and 1 GB of RAM, so use
# the lean variant instead; common_full_phone overflows the image on a first
# build. Switch back only after measuring the actual system image size.
$(call inherit-product, vendor/lineage/config/common.mk)

$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Initial shipping API level (device shipped Android 4.4.2, API 19;
# PRODUCT_SHIPPING_API_LEVEL is set to 21 in BoardConfig.mk because MTK
# Lollipop-era bootloaders are what the custom ROMs here target).
$(call inherit-product, $(SRC_TARGET_DIR)/product/product_launched_with_l.mk)

# Boot animation at half resolution saves RAM on a 1 GB device
TARGET_BOOTANIMATION_HALF_RES := true

# Device identifier. Must come after all inclusions.
PRODUCT_NAME := lineage_MITOT10
PRODUCT_DEVICE := MITOT10
PRODUCT_BRAND := MITO
PRODUCT_MODEL := MITO T10
PRODUCT_MANUFACTURER := MITO

PRODUCT_BUILD_PROP_OVERRIDES += \
    PRODUCT_NAME=MITOT10 \
    TARGET_DEVICE=MITOT10

TARGET_VENDOR_PRODUCT_NAME := MITOT10
TARGET_VENDOR_DEVICE_NAME := MITOT10
