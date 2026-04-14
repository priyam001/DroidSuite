@echo off
chcp 65001 >nul 2>&1
setlocal enabledelayedexpansion
title DroidSuite - Screen Mirroring and Management Tools
set "ADB=%~dp0scrcpy\adb.exe"
set "SCRCPY=%~dp0scrcpy\scrcpy.exe"
set "UAD=%~dp0scrcpy\uad_gui-windows.exe"
set "PHONE_IP="
set "X=!"

:: ============================================================
:: MAIN MENU
:: ============================================================
:MENU
set "choice="
cls
color 0B
echo.
echo    ____            _     _ ____        _ _       
echo   ^|  _ \ _ __ ___ (_) __^| / ___^| _   _(_) ^|_ ___ 
echo   ^| ^| ^| ^| '__/ _ \^| ^|/ _` \___ \^| ^| ^| ^| ^| __/ _ \
echo   ^| ^|_^| ^| ^| ^| (_) ^| ^| (_^| ^|___) ^| ^|_^| ^| ^| ^|^|  __/
echo   ^|____/^|_^|  \___/^|_^|\__,_^|____/ \__,_^|_^|\__\___^|
echo.
echo       DroidSuite v2.0
echo  ============================================
echo.
echo   +------------------------------------------+
echo   ^|                                          ^|
echo   ^|   [1]  Mirror via USB Cable              ^|
echo   ^|   [2]  Mirror via WiFi (Wireless)        ^|
echo   ^|   [3]  Setup Wireless Connection         ^|
echo   ^|   [4]  Disconnect Wireless               ^|
echo   ^|   [5]  Show Connected Devices            ^|
echo   ^|   [6]  Restart ADB Server                ^|
echo   ^|   [7]  Advanced Options                  ^|
echo   ^|   [8]  Manual App Uninstaller           ^|
echo   ^|   [9]  Android Debloater Tools           ^|
echo   ^|   [0]  Exit                              ^|
echo   ^|                                          ^|
echo   +------------------------------------------+
echo.
set /p "choice=  Select [0-9] >> "

if "!choice!"=="1" goto USB_MIRROR
if "!choice!"=="2" goto WIFI_MIRROR
if "!choice!"=="3" goto SETUP_WIRELESS
if "!choice!"=="4" goto DISCONNECT
if "!choice!"=="5" goto SHOW_DEVICES
if "!choice!"=="6" goto RESTART_ADB
if "!choice!"=="7" goto ADVANCED
if "!choice!"=="8" goto UNINSTALL_APP
if "!choice!"=="9" goto DEBLOATER
if "!choice!"=="0" goto EXIT

echo.
echo   [%X%] Invalid option. Press any key...
pause >nul
goto MENU

:: ============================================================
:: OPTION 1: USB MIRROR
:: ============================================================
:USB_MIRROR
cls
color 0A
echo.
echo  ============================================
echo       MIRROR VIA USB
echo  ============================================
echo.
echo   [*] Checking for USB devices...
echo.

"!ADB!" devices 2>nul | findstr /v "List" | findstr "device" >nul 2>&1
if !errorlevel! neq 0 (
    color 0C
    echo   [%X%] No USB device found%X%
    echo.
    echo   Please check:
    echo     - Phone is plugged in via USB
    echo     - USB Debugging is enabled
    echo     - You tapped "Allow" on the phone
    echo.
    echo   Press any key to go back...
    pause >nul
    goto MENU
)

echo   [OK] USB device detected%X%
echo.
echo   [*] Launching scrcpy via USB...
echo.
echo   +--------------------------------------+
echo   ^|  Alt+F     = Fullscreen              ^|
echo   ^|  Right-click = Back button           ^|
echo   ^|  Alt+H     = Home                    ^|
echo   ^|  Ctrl+C    = Quit mirror             ^|
echo   +--------------------------------------+
echo.
start "" "!SCRCPY!" -d
goto MENU

:: ============================================================
:: OPTION 2: WIFI MIRROR
:: ============================================================
:WIFI_MIRROR
cls
color 0D
echo.
echo  ============================================
echo       MIRROR VIA WIFI
echo  ============================================
echo.

:: Check if we already have a wireless connection
"!ADB!" devices 2>nul | findstr "5555" >nul 2>&1
if !errorlevel!==0 (
    echo   [OK] Wireless connection found%X%
    echo.
    echo   [*] Launching scrcpy wirelessly...
    echo.
    echo   +--------------------------------------+
    echo   ^|  Alt+F     = Fullscreen              ^|
    echo   ^|  Right-click = Back button           ^|
    echo   ^|  Alt+H     = Home                    ^|
    echo   ^|  Ctrl+C    = Quit mirror             ^|
    echo   +--------------------------------------+
    echo.
    start "" "!SCRCPY!" -e
    goto MENU
)

echo   [%X%] No wireless connection found.
echo   [*] Run Option [3] to set up wireless first.
echo.
echo   Or enter phone IP manually below.
echo   (Press Enter with no input to go back)
echo.
set "PHONE_IP="
set /p "PHONE_IP=  Phone IP: "
if "!PHONE_IP!"=="" goto MENU

echo.
echo   [*] Connecting to !PHONE_IP!:5555...
"!ADB!" connect !PHONE_IP!:5555

"!ADB!" devices 2>nul | findstr "!PHONE_IP!" >nul 2>&1
if !errorlevel! neq 0 (
    color 0C
    echo.
    echo   [%X%] Connection failed%X%
    echo   Make sure:
    echo     - Phone is on the same WiFi network
    echo     - You ran Option [3] with USB before
    echo.
    echo   Press any key to go back...
    pause >nul
    goto MENU
)

echo   [OK] Connected%X%
echo   [*] Launching scrcpy wirelessly...
echo.
start "" "!SCRCPY!" -e
goto MENU

:: ============================================================
:: OPTION 3: SETUP WIRELESS
:: ============================================================
:SETUP_WIRELESS
cls
color 0E
echo.
echo  ============================================
echo       SETUP WIRELESS CONNECTION
echo  ============================================
echo.
echo   NOTE: Your phone MUST be plugged in via USB
echo   for this initial setup.
echo.
echo   -------------------------------------------
echo   [Step 1/5] Checking for USB device...
echo   -------------------------------------------

"!ADB!" devices 2>nul | findstr /v "List" | findstr /v "5555" | findstr "device" >nul 2>&1
if !errorlevel! neq 0 (
    color 0C
    echo.
    echo   [%X%] No USB device found%X%
    echo   Plug in your phone via USB and try again.
    echo.
    echo   Press any key to go back...
    pause >nul
    goto MENU
)

echo   [OK] USB device found%X%
echo.
echo   -------------------------------------------
echo   [Step 2/5] Switching to TCP/IP mode...
echo   -------------------------------------------
"!ADB!" tcpip 5555
timeout /t 2 /nobreak >nul
echo   [OK] TCP/IP mode enabled on port 5555
echo.

echo   -------------------------------------------
echo   [Step 3/5] Detecting phone IP address...
echo   -------------------------------------------
set "PHONE_IP="
echo   [*] Searching for available network interfaces (WiFi/Hotspot)...
:: Priority-based IP detection: Prefer wlan/eth and private IP ranges
set "WLAN_IP="
set "ETH_IP="
set "PRI_IP="
set "ANY_IP="

for /f "tokens=2,4" %%a in ('^""!ADB!" shell ip -o -4 addr show ^| findstr /v "127.0.0.1"^') do (
    set "IFACE=%%a"
    set "ADDR=%%b"
    for /f "delims=/" %%c in ("!ADDR!") do set "T_IP=%%c"
    
    :: Categorize the found IP
    echo !IFACE! | findstr /i "wlan" >nul && set "WLAN_IP=!T_IP!"
    echo !IFACE! | findstr /i "eth ap" >nul && set "ETH_IP=!T_IP!"
    :: Use regex-like matching for private IP ranges
    echo !T_IP!| findstr /r "^10\." >nul && set "PRI_IP=!T_IP!"
    echo !T_IP!| findstr /r "^192\.168\." >nul && set "PRI_IP=!T_IP!"
    echo !T_IP!| findstr /r "^172\." >nul && set "PRI_IP=!T_IP!"
    set "ANY_IP=!T_IP!"
)

:: Select best candidate
if "!WLAN_IP!" neq "" (
    set "PHONE_IP=!WLAN_IP!"
) else if "!ETH_IP!" neq "" (
    set "PHONE_IP=!ETH_IP!"
) else if "!PRI_IP!" neq "" (
    set "PHONE_IP=!PRI_IP!"
) else if "!ANY_IP!" neq "" (
    set "PHONE_IP=!ANY_IP!"
)

:: Fallback to ip route if still empty
if "!PHONE_IP!"=="" (
    for /f "tokens=9" %%i in ('^""!ADB!" shell ip route 2^>nul ^| findstr "src"^"') do set "PHONE_IP=%%i"
)

:: Sanitize (remove any trailing spaces/colons if user entered port)
if "!PHONE_IP!" neq "" (
    for /f "delims=:" %%p in ("!PHONE_IP!") do set "PHONE_IP=%%p"
)

if "!PHONE_IP!"=="" (
    echo   [%X%] Could not auto-detect IP.
    set /p "PHONE_IP=  Enter phone IP manually: "
) else (
    echo   [OK] Phone IP detected: !PHONE_IP!
)
echo.

echo   -------------------------------------------
echo   [Step 4/5] Connecting to !PHONE_IP!:5555...
echo   -------------------------------------------
"!ADB!" connect !PHONE_IP!:5555
echo.

echo   -------------------------------------------
echo   [Step 5/5] Verifying connection...
echo   -------------------------------------------

"!ADB!" devices 2>nul | findstr "!PHONE_IP!" >nul 2>&1
if !errorlevel!==0 (
    color 0A
    echo.
    echo  +==========================================+
    echo  ^|                                          ^|
    echo  ^|    WIRELESS SETUP COMPLETE%X%              ^|
    echo  ^|                                          ^|
    echo  ^|    You can now UNPLUG the USB cable%X%     ^|
    echo  ^|                                          ^|
    echo  ^|    Phone IP : !PHONE_IP!
    echo  ^|    Port     : 5555                        ^|
    echo  ^|                                          ^|
    echo  ^|    Use Option [2] to start mirroring     ^|
    echo  ^|                                          ^|
    echo  +==========================================+
) else (
    color 0C
    echo.
    echo   [%X%] Connection could not be verified.
    echo   Try again or check your network settings.
)
echo.
echo   Press any key to go back...
pause >nul
goto MENU

:: ============================================================
:: OPTION 4: DISCONNECT WIRELESS
:: ============================================================
:DISCONNECT
cls
color 0C
echo.
echo  ============================================
echo       DISCONNECT WIRELESS
echo  ============================================
echo.
echo   [*] Current connections:
echo   -------------------------------------------
"!ADB!" devices
echo   -------------------------------------------
echo.

"!ADB!" devices 2>nul | findstr "5555" >nul 2>&1
if !errorlevel! neq 0 (
    echo   [%X%] No wireless connections to disconnect.
    echo.
    echo   Press any key to go back...
    pause >nul
    goto MENU
)

echo   [*] Disconnecting all wireless connections...
"!ADB!" disconnect
echo.
echo   [*] Switching ADB back to USB mode...
"!ADB!" usb 2>nul
echo.
color 0A
echo   [OK] All wireless connections removed%X%
echo.
echo   Press any key to go back...
pause >nul
goto MENU

:: ============================================================
:: OPTION 5: SHOW DEVICES
:: ============================================================
:SHOW_DEVICES
cls
color 0F
echo.
echo  ============================================
echo       CONNECTED DEVICES
echo  ============================================
echo.
"!ADB!" devices -l
echo.
echo   -------------------------------------------
echo   Status Guide:
echo   -------------------------------------------
echo     device       = Connected and ready
echo     unauthorized = Tap "Allow" on phone
echo     offline      = Device not responding
echo     no device    = Nothing connected
echo   -------------------------------------------
echo.
echo   Press any key to go back...
pause >nul
goto MENU

:: ============================================================
:: OPTION 6: RESTART ADB
:: ============================================================
:RESTART_ADB
cls
color 0E
echo.
echo  ============================================
echo       RESTART ADB SERVER
echo  ============================================
echo.
echo   [*] Killing ADB server...
"!ADB!" kill-server
echo   [OK] Server killed.
echo.
echo   [*] Starting ADB server...
"!ADB!" start-server
echo   [OK] Server started%X%
echo.
echo   [*] Current devices:
echo   -------------------------------------------
"!ADB!" devices
echo   -------------------------------------------
echo.
echo   Press any key to go back...
pause >nul
goto MENU

:: ============================================================
:: OPTION 7: ADVANCED OPTIONS
:: ============================================================
:ADVANCED
set "adv="
cls
color 0D
echo.
echo  ============================================
echo       ADVANCED OPTIONS
echo  ============================================
echo.
echo   +------------------------------------------+
echo   ^|                                          ^|
echo   ^|   [1]  Low Quality (slow WiFi)           ^|
echo   ^|   [2]  Fullscreen Mode                   ^|
echo   ^|   [3]  Record Screen to Desktop          ^|
echo   ^|   [4]  No Audio                          ^|
echo   ^|   [5]  Custom Resolution                 ^|
echo   ^|   [6]  Read Only (no touch)              ^|
echo   ^|   [7]  Stay Awake                        ^|
echo   ^|   [8]  Phone Screen Off                  ^|
echo   ^|   [0]  Back to Main Menu                 ^|
echo   ^|                                          ^|
echo   +------------------------------------------+
echo.
set /p "adv=  Select [0-8] >> "

if "!adv!"=="0" goto MENU

:: Determine which device to target (prefer wireless, fallback USB)
set "TARGET="
"!ADB!" devices 2>nul | findstr "5555" >nul 2>&1
if !errorlevel!==0 (
    set "TARGET=-e"
) else (
    set "TARGET=-d"
)

echo.

if "!adv!"=="1" (
    echo   [*] Low-quality mirror: 2M bitrate, 800px max
    start "" "!SCRCPY!" !TARGET! --video-bit-rate=2M --max-size=800
    goto ADVANCED
)
if "!adv!"=="2" (
    echo   [*] Fullscreen mirror...
    start "" "!SCRCPY!" !TARGET! --fullscreen
    goto ADVANCED
)
if "!adv!"=="3" (
    echo   [*] Recording to Desktop\mirror_recording.mp4
    start "" "!SCRCPY!" !TARGET! --record="%USERPROFILE%\Desktop\mirror_recording.mp4"
    goto ADVANCED
)
if "!adv!"=="4" (
    echo   [*] Mirror without audio...
    start "" "!SCRCPY!" !TARGET! --no-audio
    goto ADVANCED
)
if "!adv!"=="5" (
    set /p "res=  Enter max resolution (e.g. 1024): "
    echo   [*] Mirror at !res!px max...
    start "" "!SCRCPY!" !TARGET! --max-size=!res!
    goto ADVANCED
)
if "!adv!"=="6" (
    echo   [*] Read-only mirror (no touch input)...
    start "" "!SCRCPY!" !TARGET! --no-control
    goto ADVANCED
)
if "!adv!"=="7" (
    echo   [*] Mirror with stay-awake...
    start "" "!SCRCPY!" !TARGET! --stay-awake
    goto ADVANCED
)
if "!adv!"=="8" (
    echo   [*] Mirror with phone screen off...
    start "" "!SCRCPY!" !TARGET! --turn-screen-off
    goto ADVANCED
)

echo.
echo   [%X%] Invalid option: "!adv!".
pause
goto ADVANCED

:: ============================================================
:: OPTION 8: MANUAL UNINSTALL
:: ============================================================
:UNINSTALL_APP
cls
color 0C
echo.
echo  ============================================
echo       MANUAL APP UNINSTALLER
echo  ============================================
echo.
echo   [*] Detecting connected devices...
"!ADB!" devices
echo.

:: Detect target device (prefer wireless, fallback USB)
set "TARGET="
"!ADB!" devices 2>nul | findstr "5555" >nul 2>&1
if !errorlevel!==0 (
    set "TARGET=-e"
    echo   [INFO] Targeting Wireless device...
) else (
    set "TARGET=-d"
    echo   [INFO] Targeting USB device...
)
echo.
echo   [1] List all 3rd-party apps
echo   [2] Uninstall a specific package
echo   [0] Back to Main Menu
echo.
set "uni_opt="
set /p "uni_opt=  Select >> "

if "!uni_opt!"=="0" goto MENU
if "!uni_opt!"=="1" (
    echo.
    echo   [*] 3rd-Party Packages Installed:
    echo   -------------------------------------------
    "!ADB!" !TARGET! shell pm list packages -3 | sort
    echo   -------------------------------------------
    echo.
    pause
    goto UNINSTALL_APP
)
if "!uni_opt!"=="2" (
    set "pkg="
    set /p "pkg=  Enter/Paste package name (e.g. com.android.chrome): "
    if "!pkg!"=="" goto UNINSTALL_APP
    echo.
    echo   [*] Attempting to uninstall !pkg! on !TARGET!...
    "!ADB!" !TARGET! uninstall !pkg!
    echo.
    pause
    goto UNINSTALL_APP
)
goto UNINSTALL_APP

:: ============================================================
:: OPTION 9: ANDROID DEBLOATER
:: ============================================================
:DEBLOATER
set "deb_opt="
cls
color 0D
echo.
echo  ============================================
echo       ANDROID DEBLOATER TOOLS
echo  ============================================
echo.
echo   [1]  Launch Universal Debloater (GUI)
echo   [0]  Back to Main Menu
echo.
set /p "deb_opt=  Select Option >> "

if "!deb_opt!"=="0" goto MENU

:: Detect target device
set "TARGET_DEV="
"!ADB!" devices 2>nul | findstr "5555" >nul 2>&1
if !errorlevel!==0 ( set "TARGET_DEV=-e" ) else ( set "TARGET_DEV=-d" )

if "!deb_opt!"=="1" (
    echo.
    if not exist "!UAD!" (
        color 0C
        echo   [%X%] Error: Debloater executable not found at:
        echo   !UAD!
        echo.
        pause
        goto DEBLOATER
    )
    echo   [*] Launching Universal Android Debloater...
    echo   [*] Bridge: Adding local ADB to temporary PATH...
    set "OLD_PATH=%PATH%"
    set "PATH=%~dp0scrcpy;%PATH%"
    pushd "%~dp0scrcpy"
    start "" "uad_gui-windows.exe"
    popd
    set "PATH=%OLD_PATH%"
    goto DEBLOATER
)

goto DEBLOATER

:: ============================================================
:: EXIT
:: ============================================================
:EXIT
cls
color 0A
echo.
echo   Thank you for using DroidSuite%X%
echo   Goodbye.
echo.
timeout /t 2 /nobreak >nul
endlocal
exit /b