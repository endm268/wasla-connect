# Developing Wasla Connect

Issues and pull requests are welcome in Arabic or English. For transfer issues, include the Wasla and OS versions on both devices, the direction of the copy and the step where the issue occurs. Sample names and sizes are enough to describe most files.

## Run from source

The 0.3.0 release was built with Flutter 3.50.0 and Dart 3.14.0. Install Flutter and the platform toolchain, then run these commands from the project root.

```sh
flutter doctor -v
flutter pub get
flutter gen-l10n
flutter devices
```

- **Windows** requires Visual Studio with Desktop development with C++ and the matching ATL component. Run `flutter run -d windows` on a Windows machine.
- **Android** requires the Android SDK and a compatible JDK. Run `flutter run -d <android-device-id>` with an ID from `flutter devices`. Flutter provisions the Gradle wrapper on the first build.

To pair a local build, use a LAN that permits peer connections. Windows listens on TCP 47841. Rediscovery uses UDP 47842. Android folder access comes from the system folder picker.

## Package a build

For an ARM64 APK, run `flutter build apk --release --target-platform android-arm64`. The current Gradle release configuration uses the developer's local debug signing key. Android requires matching signing certificates for an in-place update.

Build the Windows app with `flutter build windows --release`. To create the per-user installer, provide the NSIS compiler and the redistributable x64 Visual C++ CRT directory. Set the two environment variables to those local paths and run this PowerShell command.

```powershell
.\packaging\windows\build-setup.ps1 -MakeNsis $env:MAKENSIS -RuntimeDirectory $env:VC_CRT_X64 -OutputDirectory .\build\dist
```

## Project layout

| Directory | Responsibility |
| --- | --- |
| `lib/ui/` | Pairing, file browser, destination picker and interactive guide |
| `lib/data/` | Discovery, authenticated sessions, transfer receipts and favorites |
| `lib/l10n/` | Interface strings and generated localizations |
| `android/app/src/main/` | Android share targets, shared-folder access and foreground service |
| `windows/runner/` | Windows tray, transfer notifications and Explorer integration |
| `packaging/windows/` | NSIS setup and packaging script |

For changes to user-facing text, edit the five `app_*.arb` files and run `flutter gen-l10n`. Before submitting a pull request, run `flutter analyze` and describe which platforms and transfer scenarios you verified.
