# TBS Tracker (com.tbs.tbstracker) — Modern Android Compatibility Patch & Installer

An unofficial manifest patch guide and Windows PowerShell installer to get the legacy **Team BlackSheep TBS Tracker** app (`v1.1.2`, released August 2017) working on modern Android devices.

> **Disclaimer:** This is an unofficial community workaround for legacy hardware compatibility and is not affiliated with or endorsed by Team BlackSheep. **Only tested on a Pixel 7 running Android 17.** Use at your own risk. The installer uninstalls any existing TBS Tracker app before installing the patched version. Uninstalling may erase the app's saved settings and other data, so back up anything important first and be prepared to set the app up again.

---

## Why This Patch Is Needed

The original 2017 `com.tbs.tbstracker` APK targets Android 4.4 (API 19). Modern Android versions block it from installing and scanning for the TBS RaceTracker hardware for two reasons:

1. **Low Target SDK Block (Android 14+):** Modern Android blocks installing apps that target old API levels unless installed via ADB with `--bypass-low-target-sdk-block`.
2. **Missing Runtime Permissions (Android 12+):** Android requires modern Bluetooth and Location permissions (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`, `ACCESS_FINE_LOCATION`, and `ACCESS_COARSE_LOCATION`) to be declared in `AndroidManifest.xml` and granted before Bluetooth Low Energy (BLE) scan results are returned to the app.

Because the 2017 APK contains no 32-bit native (`lib/`) libraries, it runs natively on modern 64-bit Android hardware once the manifest permissions are added.

---

## Repository Contents

* `Install-TBSTracker.bat` — Double-click Windows launcher that bypasses PowerShell execution policy restrictions.
* `Install-TBSTracker.ps1` — PowerShell script that detects your connected Android device, installs the patched APK with the target SDK bypass, and grants all required Bluetooth/Location permissions.
* `patch/AndroidManifest.xml` — Ready-to-use manifest with the required Android 12+ Bluetooth and Location permissions added.
* `.gitignore` — Prevents accidentally committing proprietary APKs, `.jar` tools, or ADB binaries.
* `LICENSE` — MIT License for the scripts and documentation in this repository.

*(Note: No proprietary APKs or Google SDK binaries are hosted in this repository.)*

---

## Prerequisites (Download Yourself)

1. **Original TBS Tracker APK (`v1.1.2`):** Obtain `com.tbs.tbstracker` v1.1.2 from your own backup or a trusted APK archive (e.g., APKPure) and save it as `TBS_Tracker.apk`.
2. **Java Runtime (JRE/JDK 11+):** Required to run Apktool and `uber-apk-signer`.
3. **Apktool:** Download `apktool.jar` from [apktool.org](https://apktool.org/).
4. **uber-apk-signer:** Download `uber-apk-signer.jar` from [GitHub Releases](https://github.com/patrickfav/uber-apk-signer/releases).
5. **Android SDK Platform-Tools (`adb`):** Download from [developer.android.com](https://developer.android.com/tools/releases/platform-tools).

---

## Step 1: Unpack, Patch, and Sign the APK

Place `TBS_Tracker.apk`, `apktool.jar`, and `uber-apk-signer.jar` in a working folder, open PowerShell in that folder, and run:

1. **Decompile the original APK:**
   ```powershell
   java -jar .\apktool.jar d .\TBS_Tracker.apk -o .\tbs_unpacked
   ```

2. **Replace `AndroidManifest.xml`:**
   Copy `patch/AndroidManifest.xml` from this repository over `.\tbs_unpacked\AndroidManifest.xml` (do not change `targetSdkVersion` in `apktool.yml`).

3. **Rebuild and sign the patched APK:**
   ```powershell
   java -jar .\apktool.jar b .\tbs_unpacked -o .\tbs_patched.apk
   java -jar .\uber-apk-signer.jar -a .\tbs_patched.apk
   ```
   This outputs **`tbs_patched-aligned-debugSigned.apk`**.

---

## Step 2: Install on Your Android Phone (Windows)

1. **Enable USB Debugging on your phone:**
   * Go to **Settings -> About phone** and tap **Build number** 7 times.
   * Go to **Settings -> System -> Developer options** and enable **USB debugging**.
   * Connect your phone to your PC via USB and tap **Allow** on the USB debugging prompt.
2. **Place files together:**
   Put `tbs_patched-aligned-debugSigned.apk`, `Install-TBSTracker.bat`, `Install-TBSTracker.ps1`, and your extracted `platform-tools` files (`adb.exe` and its `.dll` files) into the same folder.
3. **Run the installer:**
   Double-click **`Install-TBSTracker.bat`**.

### Manual ADB Commands (macOS / Linux / Custom Setup)
If you prefer not to use the Windows script, run these commands manually:
```bash
adb install --bypass-low-target-sdk-block tbs_patched-aligned-debugSigned.apk
adb shell pm grant com.tbs.tbstracker android.permission.BLUETOOTH_SCAN
adb shell pm grant com.tbs.tbstracker android.permission.BLUETOOTH_CONNECT
adb shell pm grant com.tbs.tbstracker android.permission.ACCESS_FINE_LOCATION
adb shell pm grant com.tbs.tbstracker android.permission.ACCESS_COARSE_LOCATION
```

---

## Step 3: Pair & Connect the TBS RaceTracker

1. Power on your **TBS RaceTracker** (blue LEDs pulsing).
2. On your phone, open **Settings -> Connected devices -> Pair new device**, select **`TBSRT`**, and enter PIN **`000000`** if prompted.
   *(Note: `TBSRT` will stay under "Saved devices" rather than "Connected" until you connect from inside the app.)*
3. Swipe down Quick Settings and make sure system **Location** is toggled **ON** (Android requires system Location to be active for BLE scans).
4. Launch **TBS Tracker** and connect to your tracker.
5. *(Optional)* Turn **USB debugging** back off in Developer options once setup is complete.

---

## Security Notes

* The original 2017 `AndroidManifest.xml` declares **no `INTERNET` permission** and **no external storage permissions**.
* The app communicates strictly over local Bluetooth Low Energy (BLE) with the RaceTracker hardware.
