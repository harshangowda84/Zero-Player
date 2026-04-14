# DirectFlow Player - Build & Setup Guide

## Prerequisites

- Flutter 3.0+
- Dart 3.0+
- Android SDK (API 21+)
- Gradle 8.0+
- JDK 11+

## Step-by-Step Setup

### 1. Clone/Navigate to Project
```bash
cd DirectFlowPlayer
```

### 2. Get Dependencies
```bash
flutter pub get
```

This will install all packages from pubspec.yaml:
- media_kit (video engine)
- media_kit_video (video widget)
- chewie (UI controls)
- dio (networking)
- path_provider (file storage)
- provider (state management)
- app_links (deep linking)
- permission_handler (permissions)
- file_picker (file selection)

### 3. Clean Build (Recommended First Time)
```bash
flutter clean
flutter pub get
```

### 4. Build APK

#### Debug APK (For Testing)
```bash
flutter build apk --debug
```

#### Release APK (For Distribution)
```bash
flutter build apk --release
```

APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

### 5. Run on Device/Emulator

#### List Connected Devices
```bash
flutter devices
```

#### Run App
```bash
flutter run
```

#### Run in Release Mode (Faster)
```bash
flutter run --release
```

## Android Configuration Checklist

✅ **AndroidManifest.xml**
- `INTERNET` permission
- `READ_EXTERNAL_STORAGE` permission
- `WRITE_EXTERNAL_STORAGE` permission
- `ACCESS_NETWORK_STATE` permission
- Custom intent filter for `myplayer://` scheme
- `android:exported="true"` on MainActivity

✅ **build.gradle.kts**
- compileSdk = 34
- minSdk = 21
- targetSdk = 34
- ExoPlayer dependencies for media_kit

✅ **gradle.properties**
- org.gradle.jvmargs=-Xmx4096m
- android.useAndroidX=true
- android.enableJetifier=true

## Environment Variables

No specific environment variables required. Flutter handles SDK paths automatically.

## Troubleshooting Build Issues

### "Could not find Flutter SDK"
```bash
flutter doctor
```
If Flutter is not found, add to PATH or set FLUTTER_HOME.

### Gradle Build Fails
```bash
flutter clean
flutter pub get
flutter build apk
```

### Media Kit Not Loading
- Ensure media_kit 1.0.0+ in pubspec.yaml
- Run: `flutter pub get`
- Rebuild: `flutter build apk`

### Permission Denied on Device
```bash
adb shell pm grant com.example.direct_flow_player android.permission.WRITE_EXTERNAL_STORAGE
adb shell pm grant com.example.direct_flow_player android.permission.READ_EXTERNAL_STORAGE
```

### Deep Links Not Working
Check AndroidManifest.xml:
```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data android:scheme="myplayer" android:host="play" />
</intent-filter>
```

Test manually:
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://example.com/video.mp4"
```

## Development & Testing

### Live Reload
```bash
flutter run
# Then press 'r' to reload, 'R' for full restart
```

### Hot Restart (Full App Restart)
Press 'R' during `flutter run`

### Debug Console
Connected to STDOUT during `flutter run`. View logs:
```bash
flutter logs
```

### Test Video Links
- **Direct MP4**: https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4
- **Direct MKV**: https://commondatastorage.googleapis.com/gtv-videos-library/sample/ElephantsDream.mp4

## Performance Optimization

### For Smooth Playback on Older Devices
Ensure in player_screen.dart:
```dart
MediaKit.ensureInitialized();
await player.play();
```

### For Large File Downloads
Check:
- Device storage space
- Network connection stability
- Timeout settings in dio_service

## Deployment

### Generate Release APK
```bash
flutter build apk --release
```

### Split APKs by Architecture
```bash
flutter build apk --split-per-abi
```

### Sign APK for Play Store
Configure signing in android/key.properties and build.gradle.kts

## Project Phases Verification

| Phase | Component | Status |
|-------|-----------|--------|
| 1 | Environment & Permissions | ✅ Complete |
| 2 | Player Screen (media_kit) | ✅ Complete |
| 3 | Deep Link Listener | ✅ Complete |
| 4 | Download Manager | ✅ Complete |

All phases implemented and ready for testing.

## Next Steps

1. Build APK: `flutter build apk --release`
2. Install on device: `adb install build/app/outputs/flutter-apk/app-release.apk`
3. Test features from checklist in README.md
4. Customize branding (app icon, colors, strings)
5. Deploy to Play Store (requires signing)

## Additional Resources

- [Flutter Documentation](https://flutter.dev/docs)
- [media_kit Package](https://pub.dev/packages/media_kit)
- [Android Manifest Guide](https://developer.android.com/guide/topics/manifest)
- [Deep Linking Best Practices](https://developer.android.com/training/app-links)
