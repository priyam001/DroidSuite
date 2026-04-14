# Screen Mirroring & Android Debloater Tool (DroidSuite.bat)

Welcome to the **Screen Mirroring & Android Debloater Tool**, a comprehensive all-in-one command-line interface for managing your Android device directly from Windows. This tool acts as an easy-to-use controller, seamlessly combining the power of [scrcpy](https://github.com/Genymobile/scrcpy) (Screen Mirroring) and [Universal Android Debloater](https://github.com/0x192/universal-android-debloater) (UAD).

## 🚀 Features

- **USB & Wireless Screen Mirroring**: Instantly view and control your Android screen with almost zero latency. Automatically pairs and configures Wi-Fi debugging!
- **Non-Blocking UI**: Multiple options (like mirroring and debloating) can be run concurrently without waiting for processes to finish, thanks to our background execution upgrade.
- **Universal Android Debloater**: Integrated directly into the script (`Option 9`). Launch the UAD GUI effortlessly to safely remove unneeded apps, disable telemetry, and free up storage. Works seamlessly with both USB and wireless connections.
- **Advanced Capabilities**: Record your Android screen to your PC natively, toggle fullscreen, stream without audio, or perform a manual application uninstall natively from the menu.

---

## 🛠️ Project Structure

- `DroidSuite.bat` - The main executable script. Simply double-click this file to launch the menu.
- `scrcpy/` - The directory containing all the magic tools.
  - `adb.exe` - The Android Debug Bridge handler.
  - `scrcpy.exe` - Handles the high-performance Screen Mirroring.
  - `uad_gui-windows.exe` - The Universal Android Debloater graphical interface.

---

## 📖 Guided Walkthrough & Commands

### Prerequisites

1. Ensure your Android device has **Developer Options** enabled.
2. Turn on **USB Debugging** right under the Developer Options.

### Step 1: Physical Setup

1. Plug your Android device into your computer via a standard USB cable.
2. Start `DroidSuite.bat`.
3. If prompted on your phone screen to "**Allow USB Debugging?**", tap **Allow/OK**.

### Step 2: Establish a Wireless Connection (Optional But Recommended)

1. In the `DroidSuite.bat` menu, select **`[3] Setup Wireless Connection`**.
2. The script will automatically verify your connection, place your device into TCP/IP mode on open port `5555`, and connect over your local Wi-Fi.
3. You can now UNPLUG the USB cable.

### Step 3: Run the Screen Mirroring

1. Select **`[2] Mirror via WiFi (Wireless)`** (or `[1]` if you're keeping it wired).
2. The `scrcpy` window will launch immediately in the background, displaying your phone's screen on your monitor.

> **Pro Tip**: Use `Option [7] Advanced` to enable features like "Record Screen" or "Stay Awake" while mirroring!

### Step 4: Open Android Debloater

1. While connected (either via Wireless or USB), select **`[9] Android Debloater`**.
2. The UAD interface will appear. It intelligently pulls the active device lists locally via the `scrcpy` path bridge.
3. Your device will appear in the top-left dropdown within the GUI.
4. You can now select individual packages or batches of OEM bloatware to remove.

### Step 5: Clean Exit

1. Close all opened GUI tools (scrcpy window, UAD window).
2. In the main menu, press **`[0]`** to exit cleanly.

---

## 📄 License

This script binds together several amazing open source tools. Please refer to their respective GitHub pages (`scrcpy` and `Universal Android Debloater`) for detailed documentation regarding their licenses.
