# android_device_oneplus_hotdogg (DRAFT, never built or booted)

LineageOS 24.0 device tree for the OnePlus 7T Pro 5G McLaren (hotdogg, HD1925).
Derived from LineageOS android_device_oneplus_hotdog (lineage-24.0, commit 5e4f6de). Apache-2.0 headers kept.
Depends on LineageOS android_device_oneplus_sm8150-common, android_kernel_oneplus_sm8150, android_hardware_oplus.

## Verified from the McLaren's own firmware (OxygenOS 12, HD1925_11_F.04) and its stock DTBO
- model HD1925, device/product OnePlus7TProNR, fingerprint OnePlus/OnePlus7TProNR/OnePlus7TProNR:12/SKQ1.220303.001/Q.202302251721, board msmnile
- boot/recovery images 96 MiB, dtbo 24 MiB, boot header v2: same as hotdog's config
- the stock DTBO has 15 overlays incl. 5 hotdogg overlays (board-id <8 2>, project 19861); they apply cleanly (fdtoverlay) onto base DTBs
  built from LineageOS's kernel 18821 sources (sm8150, sm8150-v2, sm8150p, sm8150p-v2)
- Wi-Fi board data is odm/etc/wifi/2bdwlan*.t0a (hotdog: 5bdwlan*.b0c); fingerprint firmware is gfp9608 (hotdog: gfp9558)
- stock starts the external modem helper through vendor.mdm_launcher -> init.mdm.sh (starts vendor.mdm_helper when ro.baseband is mdm/mdm2)

## Changes vs LineageOS hotdog
1. Codename hotdog -> hotdogg (lunch lineage_hotdogg).
2. lineage_hotdogg.mk: McLaren model/fingerprint/device names.
3. BoardConfig.mk: BOARD_KERNEL_SEPARATED_DTBO unset + BOARD_PREBUILT_DTBOIMAGE = prebuilt/dtbo.img (stock McLaren DTBO),
   because LineageOS's kernel has no hotdogg overlays and a Lineage-built dtbo.img would drop the SDX55M (modem) overlays.
4. init/fstab.qcom: + 5gdump (stock mounts it), nofail; + an erofs twin line (options "ro" only) after each ext4 logical-partition line, as in OnePlus's stock fstab, so switching the build to EROFS later needs only BoardConfig changes (the LineageOS kernel already has CONFIG_EROFS_FS=y).
5. proprietary-files.txt: reconciled to the McLaren (wifi, fingerprint, camera, modem helper) + 11 extras that exist in the firmware and in
   PixelOS's working McLaren list (calibrationOutput rcs, vendor/etc/acdbdata/MTP). Hashes pinned to F.04.
6. extract-files.py: add_firmware_proprietary_file=False and proprietary-firmware.txt removed, so the OTA never flashes firmware.
   NEVER flash a hotdog build: it carries the 4G phone's xbl/abl/tz/modem images.
7. MODEM: init/vendor.mdm_launcher.rc (+ module in init/Android.bp, + PRODUCT_PACKAGES in device.mk). LineageOS's sm8150-common defines
   vendor.mdm_helper (disabled) but nothing starts it; stock OnePlus, PixelOS and crDroid all define this launcher. Likely cause of "no RIL"
   in the hotdog-on-hotdogg report. Not proven until a build runs.
8. sepolicy/vendor/file_contexts (wired via BOARD_VENDOR_SEPOLICY_DIRS): one line labeling oemnvbkdaemon as vendor_mdm_helper_exec, copied from
   OnePlus's stock policy. Everything else is already in LineageOS (hardware/oplus labels the 4 modem partitions and gives vendor_mdm_helper
   access; qcom sepolicy labels init.mdm.sh and lets it start mdm_helper).
9. Fingerprint-on-display position (overlay): Y 2728 -> 2436, radius 132 -> 138, enroll bar 137 -> 143. Same offsets found independently in the
   PixelOS and crDroid McLaren trees. Not hardware-verified.
10. Ambient light sensor window (vendor.sensors.als_correction.grabrect): x 952..998 -> 912..958. PixelOS and crDroid both place the McLaren sensor 40 px
    further left (X 900 vs 940, Y unchanged). Not hardware-verified.
11. vendor.prop: Bluetooth name. 5G props stay commented out: stock sets persist.radio.multisim.config=dsds and rild.libpath, and NO 5g props.
    (PixelOS used ssss and 5g props; those are not stock.)

## Checked, needs no change
- vendor modules: libmdmdetect, libmdmimgload and sensors.ssc come from sm8150-common; the generated vendor trees define no module twice and every referenced file exists.
- audio: our mixer_paths/audio_platform_info/sound_trigger files differ from the McLaren's stock odm files by 2 / 7 / 0 lines.
- RFS symlinks (vendor/rfs/mdm/*): created by LineageOS's hardware/qcom-caf/common/common.mk (PixelOS had to add them itself).
- kernel device tree: the stock DTBO is used (item 3).

## NOT verified
- That it builds, boots, and that Wi-Fi / RIL / fingerprint / camera / haptics work.
- The DTBO override was checked against the lineage-24.0 build rules (build/make copies BOARD_PREBUILT_DTBOIMAGE; vendor/lineage generates a kernel DTBO only when
  BOARD_KERNEL_SEPARATED_DTBO or TARGET_NEEDS_DTBOIMAGE is true, and this tree unsets the first and nothing sets the second). Still check the build's dtbo.img once: about 5 MB, 15 entries.
- BOARD_SUPER_PARTITION_SIZE (hotdog's value) and BOARD_USERDATAIMAGE_PARTITION_SIZE (McLaren has 256 GB). Check on the phone.
- The ambient light sensor window shift (item 10) and crDroid's taller status bar (not adopted).
- The McLaren firmware has some older vendor interfaces than hotdog's reference (e.g. no wifidisplaysession AIDL V2), so other
  newer-HAL expectations in sm8150-common may show up as errors.
