#
# WARNING: UNTESTED WORK IN PROGRESS - see README.md
#
# Device tree for Mito T10 (MT6582, non-Treble, 1 GB RAM, 1280x800).
# Target: LineageOS 16.0 (Android 9 Pie), low_ram.

LOCAL_PATH := device/mito/MITOT10

# ---------------------------------------------------------------------------
# Kernel
# ---------------------------------------------------------------------------
ifeq ($(TARGET_PREBUILT_KERNEL),)
    LOCAL_KERNEL := $(LOCAL_PATH)/prebuilt/kernel
else
    LOCAL_KERNEL := $(TARGET_PREBUILT_KERNEL)
endif

PRODUCT_COPY_FILES += \
    $(LOCAL_KERNEL):kernel

PRODUCT_COPY_FILES_OVERRIDES += \
    root/fstab.qcom \
    root/init.qcom.sh \
    root/remount.qcom \
    root/ueventd.qcom.rc \
    recovery/root/fstab.qcom \
    recovery/root/init.qcom.sh \
    recovery/root/remount.qcom \
    recovery/root/ueventd.qcom.rc

# ---------------------------------------------------------------------------
# Permissions
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:system/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.bluetooth.xml:system/etc/permissions/android.hardware.bluetooth.xml \
    frameworks/native/data/etc/android.hardware.faketouch.xml:system/etc/permissions/android.hardware.faketouch.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:system/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:system/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:system/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:system/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:system/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.distinct.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.distinct.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.xml:system/etc/permissions/android.hardware.touchscreen.multitouch.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.xml:system/etc/permissions/android.hardware.touchscreen.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:system/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:system/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:system/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:system/etc/permissions/handheld_core_hardware.xml \
    packages/wallpapers/LivePicker/android.software.live_wallpaper.xml:system/etc/permissions/android.software.live_wallpaper.xml

# Camera: GC2145 (2 MP raw) + GC0328 (VGA yuv)
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.camera.xml:system/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:system/etc/permissions/android.hardware.camera.front.xml

# ---------------------------------------------------------------------------
# Graphics / EGL
# ---------------------------------------------------------------------------
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/egl.cfg:system/lib/egl/egl.cfg

# ---------------------------------------------------------------------------
# Graphics HAL (Pie)
# Non-Treble: bits live in /system, not /vendor.
# ---------------------------------------------------------------------------
PRODUCT_PACKAGES += \
    android.hardware.graphics.allocator@2.0-service \
    android.hardware.graphics.allocator@2.0-impl \
    android.hardware.graphics.mapper@2.0-impl \
    android.hardware.graphics.composer@2.1-impl \
    android.hardware.memtrack@1.0-impl \
    android.hardware.renderscript@1.0-impl \
    libgralloc_extra \
    libui_ext \
    libgui_ext \
    libm4u

# ---------------------------------------------------------------------------
# Audio (MT6582, speaker amp AW8155)
# ---------------------------------------------------------------------------
PRODUCT_PACKAGES += \
    android.hardware.audio@2.0-impl \
    android.hardware.audio.effect@2.0-impl \
    audio.a2dp.default \
    audio.usb.default \
    audio.r_submix.default \
    libaudio-resampler \
    tinymix

# ---------------------------------------------------------------------------
# Other HAL
# ---------------------------------------------------------------------------
PRODUCT_PACKAGES += \
    android.hardware.bluetooth@1.0-impl \
    android.hardware.keymaster@3.0-impl \
    android.hardware.light@2.0-impl \
    lights.mt6582 \
    android.hardware.power@1.0-impl \
    power.mt6582 \
    android.hardware.sensors@1.0-impl \
    sensors.mt6582 \
    android.hardware.thermal@1.0-impl \
    android.hardware.vibrator@1.0-impl \
    android.hardware.gnss@1.0-impl \
    gps.mt6582 \
    android.hardware.usb@1.0-service.basic

# Camera HAL (legacy HAL1, non-Treble)
PRODUCT_PACKAGES += \
    android.hardware.camera.provider@2.4-impl-legacy \
    libcam.client \
    libcam.utils.sensorlistener

# ---------------------------------------------------------------------------
# Wi-Fi (MTK combo)
# ---------------------------------------------------------------------------
PRODUCT_PACKAGES += \
    android.hardware.wifi@1.0-service \
    wificond \
    libwpa_client \
    hostapd \
    dhcpcd.conf \
    wpa_supplicant \
    wpa_supplicant.conf

PRODUCT_PACKAGES += \
    librs_jni \
    com.android.future.usb.accessory

PRODUCT_PACKAGES += \
    charger \
    charger_res_images \
    libnl_2 \
    libtinyxml

# ---------------------------------------------------------------------------
# Properties
# ---------------------------------------------------------------------------
PRODUCT_PROPERTY_OVERRIDES += \
    debug.hwui.renderer=skiagl \
    debug.hwui.use_buffer_age=false \
    persist.media.treble_omx=false \
    media.settings.xml=/system/etc/media_profiles.xml \
    ro.boot.btmacaddr=00:00:00:00:00:00

PRODUCT_DEFAULT_PROPERTY_OVERRIDES += \
    ro.crypto.state=unencrypted \
    ro.mount.fs=EXT4 \
    ro.secure=0 \
    ro.allow.mock.location=0 \
    ro.debuggable=1 \
    ro.zygote=zygote32 \
    camera.disable_zsl_mode=1

PRODUCT_PROPERTY_OVERRIDES += \
    dalvik.vm.dex2oat-filter=speed \
    dalvik.vm.dex2oat-swap=false

# Low-RAM / Android Go profile for a 1 GB device
PRODUCT_PROPERTY_OVERRIDES += \
    ro.config.low_ram=true \
    ro.lmk.use_minfree_levels=true

PRODUCT_AAPT_CONFIG := normal
PRODUCT_AAPT_PREF_CONFIG := mdpi
