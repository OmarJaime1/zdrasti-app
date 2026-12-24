# Developing Zdrasti 2.0

DEV-001 lives in `app/`. Run commands there. Leave `zdrasti_flutter/` and the existing backend untouched. No environment file, account, API key or service is required. Initial SDK installation, package resolution and web artifact downloads require internet.

## Windows setup

Tested with Git 2.56.1.windows.2, Flutter stable 3.44.9 (6b182d2c) and bundled Dart 3.12.2. Install Git for Windows and Chrome. The pinned release tag can show as `[user-branch]` in Flutter doctor. Open a fresh PowerShell window. For a new installation only, run the following and add the same bin directory to the user PATH for subsequent sessions.

```powershell
git clone --branch 3.44.9 --depth 1 https://github.com/flutter/flutter.git "$HOME\flutter-3.44.9"
$env:Path = "$HOME\flutter-3.44.9\bin;$env:Path"
```

From the repository root on a feature branch based on v2, run

```powershell
git --version
flutter --version
dart --version
flutter doctor
Set-Location app
flutter pub get
flutter gen-l10n
flutter run -d chrome
```

Edit both ARB files in `lib/l10n/` and regenerate after translation changes. Generated Dart localization sources are excluded from version control. The SDK pins the compatible intl version. Material components come from Flutter. cupertino_icons supplies the adaptive icon font requested by the web compiler.

## Checks

From `app/`, run

```powershell
dart format --output=none --set-exit-if-changed lib/main.dart test
flutter analyze
flutter test
flutter build web
```

Formatting covers handwritten Dart. The PR workflow repeats these checks on Linux for changes to the new package or workflow targeting v2. It does not publish artifacts or test devices.

Android requires Android Studio, a compatible JDK, Android SDK and command-line tools. Review licenses with `flutter doctor --android-licenses`, check `flutter doctor -v`, then use `flutter build apk --debug`. For iOS use macOS with Xcode and the iOS simulator installed and run `flutter build ios --simulator`. Use `flutter devices` and `flutter run -d <device-id>` for device checks. Identifiers are provisional. Do not use this scaffold for distribution.

## DEV-001 review

Acceptance scope is the independent scaffold, responsive five-destination navigation, localized prototype and demo route, session language and brightness controls, and repeatable checks. See [the task](tasks/DEV-001.md) for boundaries. Files include the three platform runners, package configuration, shell, ARBs, widget tests, PR workflow and v2 tracking documents.

UI-001 owns persistent preferences and screen refinement. The map and companion remain placeholders. No browser offline reload, native typography review, real lesson, paid integration or production readiness is implied.

### Local results on Windows

Flutter 3.50.4 with Dart 3.14.4 initially reported versions but dartvm.exe disappeared twice. The pinned 3.44.9 SDK above worked without changing security settings.

- Package resolution and localization generation passed.
- Formatting passed for two files with zero changes. Analysis found no issues.
- All five widget tests passed, including demo navigation and back, all destinations at 320 x 568 and 1280 x 800 at 200% text, language and selection through resizing at 150%, and brightness changes.
- Release web build passed in 40.6 seconds with a successful Wasm dry run. The final build included both icon fonts. No interactive browser session or offline reload was tested.
- Flutter doctor detected Chrome. Android SDK missing, so no APK build. iOS requires macOS and Xcode. Missing Windows desktop tooling does not affect the requested targets.
