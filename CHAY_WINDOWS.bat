@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
cd /d "%~dp0"

where adb >nul 2>nul
if errorlevel 1 (
    if exist "%~dp0tools\platform-tools\windows\adb.exe" (
        set "PATH=%~dp0tools\platform-tools\windows;%PATH%"
    ) else (
        echo [LOI] Chua tim thay adb.exe!
        echo Huong dan nhanh cho Windows:
        echo  1. Tai Android SDK Platform-Tools cho Windows tu Google:
        echo     https://developer.android.com/tools/releases/platform-tools
        echo  2. Giai nen va chep toan bo file vao thu muc:
        echo     %~dp0tools\platform-tools\windows\
        echo  3. Bam dup lai file CHAY_WINDOWS.bat nay.
        pause
        exit /b 1
    )
)

:MENU
cls
echo ================================================================
echo   BLACKBERRY KEY2 LE (BBE100-4) - CONG CU CAI DAT VA TOI UU
echo   (Giao dien LineageOS 22.2 goc - Android 15)
echo ================================================================
echo  1. Kiem tra dien thoai da ket noi ADB / Fastboot chua
echo  2. Cai BlackBerry Keyboard + APatch + chep module Play Integrity
echo  3. Cai Fix VoLTE Viettel vao /vendor (can may da root APatch)
echo  4. Bat Space sang man + Toi uu Pin + Chan OTA
echo  5. Khoi dong lai may (adb reboot)
echo  6. Kiem tra song VoLTE va trang thai he thong
echo  7. Tat Che do nha phat trien + khoa muot 0.25x + tat USB Debug
echo  0. Thoat
echo ================================================================
set /p choice=Nhap so [0-7] roi nhan Enter: 

if "%choice%"=="1" goto CHK
if "%choice%"=="2" goto APPS
if "%choice%"=="3" goto VOLTE
if "%choice%"=="4" goto OPT
if "%choice%"=="5" goto REBOOT
if "%choice%"=="6" goto VERIFY
if "%choice%"=="7" goto FINALIZE
if "%choice%"=="0" exit /b 0
goto MENU

:CHK
adb devices -l
fastboot devices
pause
goto MENU

:APPS
adb wait-for-device
if exist "apps\com.blackberry.keyboard.apk" (
    adb install -r --bypass-low-target-sdk-block "apps\com.blackberry.keyboard.apk"
    adb shell ime enable com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME
    adb shell ime set com.blackberry.keyboard/com.blackberry.inputmethod.core.BlackBerryIME
)
if exist "playintegrity\APatch_11307.apk" (
    adb install -r "playintegrity\APatch_11307.apk"
)
adb shell mkdir -p /sdcard/Download/bbkey2le_modules
for %%f in (NeoZygisk-v2.4-289-release.zip TEESimulator-RS-v6.0.1-282-Release.zip v53-Integrity-Box-14-12-2026.zip) do (
    if exist "playintegrity\%%f" adb push "playintegrity\%%f" "/sdcard/Download/bbkey2le_modules/%%f"
)
echo Xong! Mo APatch tren dien thoai va nap 3 file trong Download/bbkey2le_modules.
pause
goto MENU

:VOLTE
adb wait-for-device
adb push "tools\volte-pdc\bin\viettel_volte_pdc" /data/local/tmp/viettel_volte_pdc
adb push "tools\volte-pdc\vendor\viettel_volte.rc" /data/local/tmp/viettel_volte.rc
adb shell "su -c 'mount -o rw,remount /vendor'"
adb shell "su -c 'cp /data/local/tmp/viettel_volte_pdc /vendor/bin/viettel_volte_pdc && chown root:shell /vendor/bin/viettel_volte_pdc && chmod 0755 /vendor/bin/viettel_volte_pdc && chcon u:object_r:qrtr_exec:s0 /vendor/bin/viettel_volte_pdc'"
adb shell "su -c 'cp /data/local/tmp/viettel_volte.rc /vendor/etc/init/viettel_volte.rc && chown root:root /vendor/etc/init/viettel_volte.rc && chmod 0644 /vendor/etc/init/viettel_volte.rc && chcon u:object_r:vendor_configs_file:s0 /vendor/etc/init/viettel_volte.rc'"
adb shell "su -c 'grep -q viettel_volte_pdc /vendor/etc/selinux/vendor_file_contexts || printf /\\050vendor\\174system/vendor\\051/bin/viettel_volte_pdc\\tu:object_r:qrtr_exec:s0\\n >> /vendor/etc/selinux/vendor_file_contexts'"
adb shell "su -c 'chcon u:object_r:vendor_configs_file:s0 /vendor/etc/selinux/vendor_file_contexts && rm -f /data/local/tmp/viettel_volte_pdc /data/local/tmp/viettel_volte.rc && sync && mount -o ro,remount /vendor'"
echo Xong Fix VoLTE Viettel! Hay chon muc 5 de khoi dong lai may.
pause
goto MENU

:OPT
adb wait-for-device
adb shell "su -c 'mount -o rw,remount /vendor'"
for %%k in (stmpe.kl stmpe_azerty.kl stmpe_qwertz.kl) do (
    adb shell su -c "if [ -f /vendor/usr/keylayout/%%k ]; then sed -i -E 's/^key 57[[:space:]]+SPACE.*$/key 57    SPACE             WAKE/' /vendor/usr/keylayout/%%k && chmod 644 /vendor/usr/keylayout/%%k && chown root:root /vendor/usr/keylayout/%%k && chcon u:object_r:vendor_keylayout_file:s0 /vendor/usr/keylayout/%%k; fi"
)
adb shell "su -c 'sync && mount -o ro,remount /vendor'"
adb shell "su -c 'settings put global device_idle_constants light_after_inactive_to=180000,inactive_to=600000,sensing_to=0,locating_to=0,motion_inactive_to=60000,idle_after_inactive_to=600000,idle_to=3600000,idle_factor=2.0,max_idle_to=21600000'"
adb shell "su -c 'dumpsys deviceidle whitelist +com.android.dialer && dumpsys deviceidle whitelist +com.android.messaging'"
adb shell "su -c 'if pm list packages | grep -qx package:com.zing.zalo; then dumpsys deviceidle whitelist +com.zing.zalo && am set-standby-bucket com.zing.zalo active; fi'"
adb shell "su -c 'if pm list packages | grep -qx package:com.blackberry.keyboard; then am set-standby-bucket com.blackberry.keyboard active; fi'"
adb shell "su -c 'cmd appops set com.android.dialer USE_FULL_SCREEN_INTENT allow || true'"
adb shell "su -c 'settings put secure wake_gesture_enabled 0 && settings put secure double_tap_to_wake 0 && settings put system keyboard_pin_input 1 && settings put system keyboard_vibration_enabled 0 && settings put system keyboard_backlight_timeout 2000 && settings put system keyboard_adaptive_brightness 1 && settings put system keyboard_backlight_high_brightness_off 1 && settings put system keyboard_backlight_only_when_pressed 1 && sm fstrim'"
adb shell "su -c 'mount -o rw,remount / && if [ -f /system/system_ext/priv-app/Updater/Updater.apk ]; then mv /system/system_ext/priv-app/Updater/Updater.apk /system/system_ext/priv-app/Updater/Updater.apk.disabled; fi && (grep -q lineage.updater.uri /system/build.prop || printf \\nlineage.updater.uri=http://127.0.0.1:1/\\n >> /system/build.prop) && chmod 0600 /system/build.prop && chcon u:object_r:system_file:s0 /system/build.prop && sync && mount -o ro,remount /'"
adb shell "su -c 'pm disable com.google.android.gms/.update.SystemUpdateActivity >/dev/null 2>&1 || true'"
for %%p in (com.google.android.apps.wellbeing com.google.android.feedback com.google.android.marvin.talkback com.google.android.partnersetup com.google.android.projection.gearhead com.android.adservices.api com.android.ondevicepersonalization.services com.android.federatedcompute.services com.android.dreams.basic com.android.dreams.phototable com.android.egg com.android.bookmarkprovider com.android.DeviceAsWebcam com.android.apps.tag com.android.fmradio com.caf.fmradio org.lineageos.jelly org.lineageos.audiofx org.lineageos.backgrounds com.stevesoltys.seedvault org.calyxos.backup.contacts) do (
    adb shell pm disable-user --user 0 %%p >nul 2>nul
)
echo Xong Space Wake + Toi uu + Chan OTA! Hay khoi dong lai may (muc 5).
pause
goto MENU

:REBOOT
adb reboot
echo Da khoi dong lai may! Cho may len song (~60 giay).
pause
goto MENU

:VERIFY
adb shell "su -c 'dumpsys telephony.registry | grep -iE IMS_REGISTRATION_STATE\|isVolteEnabled\|mOperatorAlphaLong && grep -n SPACE /vendor/usr/keylayout/stmpe.kl && ls -la /vendor/bin/viettel_volte_pdc'"
pause
goto MENU

:FINALIZE
adb shell "settings put global development_settings_enabled 0 && settings put global window_animation_scale 0.25 && settings put global transition_animation_scale 0.25 && settings put global animator_duration_scale 0.25"
set /p offadb=Tat luon Go loi USB de rut cap? (y/n): 
if /i "%offadb%"=="y" adb shell settings put global adb_enabled 0
pause
goto MENU
