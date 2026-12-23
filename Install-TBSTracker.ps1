param(
    [string]$ApkPath = "$PSScriptRoot\tbs_patched-aligned-debugSigned.apk"
)

$ErrorActionPreference = "Stop"

# Locate adb.exe in the script folder first, then fall back to system PATH
$Adb = if (Test-Path "$PSScriptRoot\adb.exe") { "$PSScriptRoot\adb.exe" } else { "adb.exe" }

if (-not (Get-Command $Adb -ErrorAction SilentlyContinue)) {
    Write-Host "ERROR: Could not find adb.exe." -ForegroundColor Red
    Write-Host "Place adb.exe (and its DLLs) in this folder or add Platform-Tools to your system PATH." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

if (-not (Test-Path $ApkPath)) {
    Write-Host "ERROR: Could not find APK at: $ApkPath" -ForegroundColor Red
    Write-Host "Place tbs_patched-aligned-debugSigned.apk in the same folder as this script." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# Find active online devices only (ignores offline emulators)
$Devices = & $Adb devices | Select-String "\tdevice$" | ForEach-Object { ($_ -split "\t")[0] }

if (-not $Devices) {
    Write-Host "ERROR: No authorized Android device found. Plug in your phone with USB Debugging enabled." -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

$Serial = if ($Devices -is [array]) {
    Write-Host "Multiple active devices detected:" -ForegroundColor Yellow
    for ($i = 0; $i -lt $Devices.Count; $i++) { Write-Host "  [$i] $($Devices[$i])" }
    $Choice = Read-Host "Enter the number of the target device"
    $Devices[[int]$Choice]
} else {
    $Devices
}

Write-Host "`nTargeting device: $Serial" -ForegroundColor Cyan

# Uninstall existing version if present
Write-Host "Cleaning up any existing version..."
& $Adb -s $Serial uninstall com.tbs.tbstracker 2>$null | Out-Null

# Install the patched APK
Write-Host "Installing patched TBS Tracker APK..." -ForegroundColor Cyan
& $Adb -s $Serial install --bypass-low-target-sdk-block "$ApkPath"

# Grant required Bluetooth and Location permissions
$Permissions = @(
    "android.permission.BLUETOOTH_SCAN",
    "android.permission.BLUETOOTH_CONNECT",
    "android.permission.ACCESS_FINE_LOCATION",
    "android.permission.ACCESS_COARSE_LOCATION"
)

Write-Host "Granting Bluetooth and Location permissions..." -ForegroundColor Cyan
foreach ($Perm in $Permissions) {
    & $Adb -s $Serial shell pm grant com.tbs.tbstracker $Perm
    Write-Host "  Granted $Perm" -ForegroundColor Green
}

Write-Host "`nDone! Ensure Location is ON in Quick Settings, power on your RaceTracker, and launch the app." -ForegroundColor Green
Read-Host "Press Enter to close"
