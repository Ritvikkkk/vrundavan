# Development Setup Guide

Complete guide for setting up the Vrundavan development environment.

## Table of Contents
1. [System Requirements](#system-requirements)
2. [Installation Steps](#installation-steps)
3. [IDE Setup](#ide-setup)
4. [Testing Setup](#testing-setup)
5. [Troubleshooting](#troubleshooting)

---

## System Requirements

### Global Requirements
- **Git**: 2.40+
- **Flutter**: 3.7.2+
- **Dart**: 3.7.2+

### Platform-Specific

#### macOS (for iOS/macOS development)
- **macOS**: 12.0+
- **Xcode**: 14.0+
- **CocoaPods**: 1.13+
- **Command Line Tools**: Yes (install via Xcode)

```bash
# Verify Xcode
xcode-select --install

# Verify CocoaPods
sudo gem install cocoapods
```

#### Windows (for Windows/Android development)
- **Windows**: 10/11 Pro or higher
- **Visual Studio**: 2022 Community+ with C++ tools
- **Android SDK**: API 21+

#### Linux (for Linux development)
- **Ubuntu**: 20.04+
- **Build essentials**:
  ```bash
  sudo apt-get install clang cmake ninja-build pkg-config libgtk-3-dev
  ```

#### Android (for Android development - all platforms)
- **Android Studio**: Latest stable
- **Android SDK**: API 21+ (minimum), API 34+ (target)
- **Java SDK**: 17+

---

## Installation Steps

### 1. Install Flutter

#### macOS / Linux
```bash
# Clone Flutter repository
git clone https://github.com/flutter/flutter.git -b stable
export PATH="$PATH:`pwd`/flutter/bin"

# Add to ~/.bashrc or ~/.zshrc
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.zshrc

# Verify installation
flutter doctor
```

#### Windows (PowerShell)
```powershell
# Navigate to desired location
cd C:\src

# Clone Flutter repository
git clone https://github.com/flutter/flutter.git -b stable
$env:Path += ";C:\src\flutter\bin"

# Add to environment variables permanently (GUI or):
[Environment]::SetEnvironmentVariable("Path", $env:Path + ";C:\src\flutter\bin", "User")

# Verify
flutter doctor
```

### 2. Configure Flutter

```bash
# Accept Android licenses
flutter doctor --android-licenses

# Download required dependencies
flutter pub get

# Enable all platforms
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop
flutter config --enable-linux-desktop
flutter config --enable-web
```

### 3. Clone Vrundavan Repository

```bash
# Clone the repository
git clone <repository-url> vrundavan
cd vrundavan

# Install dependencies
flutter pub get

# Generate code (Hive, BLoC, etc.)
flutter pub run build_runner build
```

### 4. Platform-Specific Setup

#### Android Setup

```bash
# Verify Android SDK
flutter doctor

# If issues, configure Android SDK path:
# Linux/macOS: ~/.bashrc or ~/.zshrc
export ANDROID_SDK_ROOT=$HOME/Library/Android/sdk  # macOS
export ANDROID_SDK_ROOT=$HOME/Android/Sdk         # Linux

# Windows: Set ANDROID_SDK_ROOT environment variable
```

**Android Studio Setup:**
1. Open Android Studio
2. Go to Preferences/Settings > Languages & Frameworks > Android SDK
3. Ensure SDK Tools installed:
   - Android SDK Build-Tools (34+)
   - Android Emulator
   - Android SDK Platform (API 34+)
   - Intel HAXM (Intel processors)

#### iOS Setup

```bash
# Update pods
cd ios
pod repo update
pod install --repo-update
cd ..

# For M1/M2 Macs, add to Podfile if needed:
# post_install do |installer|
#   installer.pods_project.targets.each do |target|
#     flutter_additional_ios_build_settings(target)
#     target.build_configurations.each do |config|
#       config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] ||= [
#         '$(inherited)',
#         'PERMISSION_LOCATION=1',
#       ]
#     end
#   end
# end
```

#### Web Setup

```bash
# Install Chrome (required for web development)
# Enable web on Flutter
flutter config --enable-web

# Chrome should launch automatically with `flutter run -d chrome`
```

---

## IDE Setup

### Visual Studio Code (Recommended)

#### 1. Install Extensions
```
1. Flutter (Dart Code)
2. Dart (Dart Code)
3. Flutter Intl (Localizely)
4. Code Spell Checker
5. GitLens (optional)
```

#### 2. Configure settings.json

```json
{
  "[dart]": {
    "editor.formatOnSave": true,
    "editor.defaultFormatter": "Dart-Code.dart-code",
    "editor.codeActionsOnSave": {
      "source.fixAll": "explicit",
      "source.organizeImports": "explicit"
    }
  },
  "dart.enableSdkFormatter": true,
  "dart.lineLength": 100,
  "dart.previewFlutterUiGuides": true,
  "dart.showTodos": true,
  "flutter.allowAnalytics": false,
  "flutter.hotReloadOnSave": "all"
}
```

#### 3. Create Launch Configurations (.vscode/launch.json)

```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "name": "Flutter: Android",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": ["--flavor", "dev"],
      "deviceId": "android"
    },
    {
      "name": "Flutter: iOS",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "args": ["--flavor", "dev"],
      "deviceId": "iphone"
    },
    {
      "name": "Flutter: Web",
      "type": "dart",
      "request": "launch",
      "program": "lib/main.dart",
      "deviceId": "chrome"
    }
  ]
}
```

### Android Studio

#### 1. Install Plugins
- Flutter
- Dart
- EditorConfig
- Rainbow Brackets

#### 2. Configure Settings
1. File > Settings > Languages & Frameworks > Dart
   - Enable Dart support
   - Format code on save
   - Strict mode analysis

2. File > Settings > Tools > Actions on Save
   - Reformat code
   - Organize imports

#### 3. Create Run Configurations
1. Run > Edit Configurations
2. Add Flutter Configuration
3. Set program path: `lib/main.dart`

### Xcode (for iOS development)

#### 1. Open iOS Project
```bash
cd ios
open Runner.xcworkspace  # NOT Runner.xcodeproj
```

#### 2. Configure Signing
1. Select Runner project
2. Select Runner target
3. Go to Signing & Capabilities
4. Select team and bundle identifier
5. Ensure provisioning profile is correct

---

## Testing Setup

### Unit Testing

```bash
# Run all tests
flutter test

# Run tests with coverage
flutter test --coverage

# Run specific test file
flutter test test/domain/usecases/get_products_test.dart

# Run tests matching pattern
flutter test --name "GetProducts"
```

### Widget Testing

```bash
# Run widget tests
flutter test test/presentation/widgets/

# Run with verbose output
flutter test -v
```

### Integration Testing

```bash
# Run integration tests
flutter test integration_test/

# Run on specific device
flutter test integration_test/ -d chrome
```

### Generate Coverage Report

```bash
# Generate HTML coverage report
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

---

## Helpful Commands

### Development

```bash
# Run app with different flavors
flutter run --flavor dev

# Run with verbose logging
flutter run -v

# Run in debug mode
flutter run --debug

# Run in release mode
flutter run --release

# Run in profile mode
flutter run --profile

# Hot reload
r

# Hot restart
R

# Quit
q
```

### Code Generation

```bash
# One-time generation
flutter pub run build_runner build

# Watch mode (regenerates on file changes)
flutter pub run build_runner watch

# Clean generated files
flutter pub run build_runner clean

# Force rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

### Code Quality

```bash
# Format code
dart format lib/

# Run analyzer
flutter analyze

# Check for issues
flutter analyze --fatal-infos

# Get dependencies info
flutter pub list
```

### Build & Release

```bash
# APK
flutter build apk --release

# App Bundle (for Play Store)
flutter build appbundle --release

# iOS
flutter build ios --release

# Web
flutter build web --release

# Windows
flutter build windows --release

# macOS
flutter build macos --release

# Linux
flutter build linux --release
```

---

## Device Setup

### Android Emulator

```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_name>

# Or via Android Studio (AVD Manager)
```

### iOS Simulator

```bash
# List available simulators
xcrun simctl list devices available

# Launch simulator
open -a Simulator

# Or via Xcode (Xcode > Open Developer Tool > Simulator)
```

### Physical Device - Android

```bash
# Enable Developer Options
# Settings > About Phone > Build Number (tap 7 times)

# Enable USB Debugging
# Settings > Developer Options > USB Debugging

# Connect via USB

# List connected devices
flutter devices

# Run on device
flutter run
```

### Physical Device - iOS

```bash
# Connect iPhone via USB

# Trust the computer on device

# List connected devices
flutter devices

# Run on device (may require provisioning)
flutter run

# If issues, open Xcode project and build
cd ios
open Runner.xcworkspace
# Select device and build
```

---

## Troubleshooting

### Flutter Doctor Issues

```bash
# Run comprehensive check
flutter doctor -v

# Fix most common issues automatically
flutter doctor --android-licenses
flutter pub get
flutter clean
flutter pub run build_runner clean
```

### Build Issues

#### Gradle Errors (Android)

```bash
# Clean gradle cache
cd android
./gradlew clean
cd ..

# Rebuild
flutter clean
flutter pub get
flutter build apk
```

#### Pod Errors (iOS)

```bash
# Remove pods
cd ios
rm Podfile.lock
rm -rf Pods
pod deintegrate
pod install --repo-update
cd ..

# Rebuild
flutter clean
flutter pub get
flutter run
```

#### Build Runner Issues

```bash
# Clean generated files
flutter pub run build_runner clean

# Rebuild
flutter pub run build_runner build --delete-conflicting-outputs
```

### Runtime Issues

#### Null Safety Errors

```bash
# Ensure null safety enabled in pubspec.yaml
environment:
  sdk: ^3.7.2

# Check loose dependencies
flutter pub outdated
```

#### Package Conflicts

```bash
# Check for dependency issues
flutter pub get
flutter pub list

# Resolve conflicts
flutter pub upgrade
flutter pub downgrade
```

#### Hot Reload Not Working

```bash
# Hot restart (slower but more reliable)
R

# Full restart
flutter run

# Clean and rebuild
flutter clean
flutter pub get
flutter run
```

### Performance Issues

```bash
# Run in profile mode
flutter run --profile

# Check frame rendering metrics
# Enable Dart DevTools > Timeline tab

# Build release version for testing
flutter run --release
```

---

## Git Workflow for Development

```bash
# 1. Create feature branch
git checkout -b feat/feature-name

# 2. Make changes and commit
git add .
git commit -m "feat: commit message"

# 3. Keep updated with main
git fetch origin
git rebase origin/main

# 4. Push to remote
git push origin feat/feature-name

# 5. Create Pull Request

# 6. After merge, clean up
git checkout main
git pull origin main
git branch -d feat/feature-name
```

---

## Environment Variables (Optional)

Create `.env` file in project root (if implementing dotenv):

```
API_URL=https://api.example.com
API_TIMEOUT=30
LOG_LEVEL=debug
```

Then in code:
```dart
// pubspec.yaml
dependencies:
  flutter_dotenv: ^5.1.0

// main.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load(fileName: ".env");
  runApp(const MyApp());
}

// Usage
String apiUrl = dotenv.env['API_URL'] ?? 'https://api.example.com';
```

---

## Getting Help

1. **Check Flutter Documentation**: https://flutter.dev
2. **Search Stack Overflow**: Tag: `flutter`
3. **GitHub Issues**: Check existing issues
4. **Slack/Discord**: Flutter community channels
5. **Ask Team**: Reach out to development team

---

## Next Steps

1. ✅ Setup development environment
2. ✅ Clone repository
3. ✅ Install dependencies
4. ✅ Configure IDE
5. ⏭ Read [ARCHITECTURE.md](./ARCHITECTURE.md)
6. ⏭ Read [CONTRIBUTING.md](./CONTRIBUTING.md)
7. ⏭ Run `flutter run` to launch app

---

**Happy Coding! 🚀**

*Last Updated: March 2026*