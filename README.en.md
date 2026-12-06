<p align="center"><img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" width="76" height="76" alt=""></p>
<h1 align="center">Wasla Connect · وصلة</h1>
<p align="center">Move files and folders between an Android phone and a Windows PC over Wi-Fi.</p>
<p align="center"><a href="README.md" lang="ar">العربية</a> · <strong>English</strong></p>

## Download

Open this page on each device and select its download below. Anyone can download the installers without a GitHub account. **0.3.0 is a preview release.**

| Device | Installer |
| --- | --- |
| Windows PC (x64) | [Download the Windows installer](https://github.com/endm268/wasla-connect/releases/download/v0.3.0/WaslaConnect-Setup-0.3.0-x64.exe) |
| Android 8+ phone (ARM64) | [Download the Android APK](https://github.com/endm268/wasla-connect/releases/download/v0.3.0/WaslaConnect-0.3.0-arm64.apk) |

**On your PC**, open the downloaded `.exe`, follow the installer, then launch **Wasla Connect** from your desktop or the Start menu. Windows may show an “Unknown publisher” notice because this preview installer is unsigned.

**On your phone**, open the downloaded `.apk`. If Android asks, allow the app that opened the file to install it, then tap **Install** and **Open**. You can turn off that source’s installation permission afterwards.

The Android preview uses a development signing key. SHA-256 checksums are available on the [release page](https://github.com/endm268/wasla-connect/releases/tag/v0.3.0).

![Wasla showing example shared phone folders next to the PC destination pane.](docs/images/files-en.png)

## Your first transfer

1. Connect both devices to the same local network and open Wasla on each. On the phone, tap **Scan pairing code**, allow camera access and scan the QR code displayed in Wasla on Windows. You only need to pair once.
2. On the phone, select a folder and grant access. Choose a camera folder to copy photos out, or a destination such as `hero` to receive files. You can revoke each folder separately.
3. Open **Files** on Windows. Choose a PC folder and select **To computer** beside the item you want to copy. To send a folder the other way, select **Send a computer folder**, choose the phone destination and select **Copy here**. Select **Open folder** when the copy finishes.

## Everyday transfers

| Task | How it works |
| --- | --- |
| Reuse a destination | Open a writable phone folder in Wasla on Windows and select the star. The folder appears as a shortcut in the destination picker. |
| Resume an interrupted copy | Reconnect and select **Resume transfer**. Wasla verifies completed files and skips them. A file interrupted partway starts again from the beginning. |
| Share from another app | On Android, share one or more files to Wasla and confirm. On Windows, select **Receive shared files** and pick a destination. From Windows Explorer, right-click a file or folder and choose **Send with Wasla**. |
| Import new photos | Select a phone image folder and a local destination. Wasla compares the image contents, including files with different names. Review the new-photo count and select **Copy now**. |

## Connection and background transfers

Files travel directly between devices over TLS. The QR pairing invitation lasts three minutes. The phone uses the camera to scan it and the Android system picker to grant access to the folders you select.

Enable background transfers on the phone to keep copying while using another app. Its foreground-service notification includes a stop action. Closing the Windows window keeps Wasla in the system tray. If pairing fails, check that the network permits devices to reach each other and that Windows allows Wasla on your private network.

The interface supports Arabic, English, Spanish, French and Simplified Chinese. Use the question-mark icon for an interactive guide with sample files.

## Development

One Flutter project powers both platforms. See the [build and contribution guide](CONTRIBUTING.md) for local builds, installer packaging and issue reporting. Wasla’s source code is available under the [MIT license](LICENSE).
