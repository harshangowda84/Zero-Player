# DirectFlow Player - Configuration Reference

Complete configuration details for all system files.

---

## pubspec.yaml - Dependency Configuration

**Current Version**: 1.0.0+1

### Core Dependencies

#### Video Playback (media_kit)
```yaml
media_kit: ^1.0.0              # Video engine (MPV-based)
media_kit_video: ^1.0.0        # Video widget wrapper
media_kit_libs_video: ^1.0.0   # Video codec libraries
```
**Why**: media_kit provides hardware acceleration and better buffering than video_player.

#### UI Controls
```yaml
chewie: ^1.7.0                 # Chewie video controls
video_player: ^2.7.0           # Base video player interface
```
**Why**: Chewie provides native-looking Android controls over media_kit.

#### Networking & Storage
```yaml
dio: ^5.3.0                    # HTTP client with progress tracking
path_provider: ^2.1.0          # Access Documents directory
```
**Why**: dio supports download progress callbacks; path_provider handles cross-platform directory access.

#### Deep Linking
```yaml
app_links: ^4.0.1              # Deep link and app link handling
```
**Why**: Handles both initial links (app launch) and stream-based links (running app).

#### State Management
```yaml
provider: ^6.0.0               # State management
```
**Why**: Lightweight, testable state management for providers.

#### Additional
```yaml
permission_handler: ^11.4.3    # Runtime permissions
file_picker: ^6.0.0            # File selection (future use)
intl: ^0.19.0                  # Internationalization
```

### Adding New Dependencies

```bash
flutter pub add package_name
```

Example:
```bash
flutter pub add sqflite  # For local database
```

---

## AndroidManifest.xml - Android Configuration

**Location**: `android/app/src/main/AndroidManifest.xml`

### Permissions Block

```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

**INTERNET**: Required for streaming videos and downloading files
**READ_EXTERNAL_STORAGE**: Required to read downloaded videos from device storage
**WRITE_EXTERNAL_STORAGE**: Required to save downloaded videos to device
**ACCESS_NETWORK_STATE**: Optional but useful for checking internet connectivity

### Activity Configuration

```xml
<activity
    android:name=".MainActivity"
    android:exported="true"
    android:launchMode="singleTask"
    android:configChanges="orientation|keyboardHidden|keyboard|screenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
    android:hardwareAccelerated="true"
    android:windowSoftInputMode="adjustResize">
```

**android:exported="true"**: Allows system to route deep links to this activity
**android:launchMode="singleTask"**: Prevents multiple instances when launching via deep link
**android:configChanges**: Handles config changes without restarting activity
**android:hardwareAccelerated="true"**: Enables GPU acceleration for video rendering
**android:windowSoftInputMode="adjustResize"**: Keyboard handling

### Intent Filters

```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="myplayer"
        android:host="play" />
</intent-filter>
```

**action.VIEW**: Handles links and deep links
**BROWSABLE**: App can receive web requests
**DEFAULT**: Required for non-explicit intents
**android:scheme="myplayer"**: Custom URL scheme (myplayer://)
**android:host="play"**: Expected host (myplayer://play)
**android:autoVerify="true"**: Android verifies the app can handle these links

---

## build.gradle.kts - Android Build Configuration

**Location**: `android/app/build.gradle.kts`

### SDK Configuration

```kotlin
android {
    namespace = "com.example.direct_flow_player"
    compileSdk = 34              // Latest Android version
    
    defaultConfig {
        applicationId = "com.example.direct_flow_player"
        minSdk = 21               // Android 5.0 (Lollipop)
        targetSdk = 34            // Latest Android version
        versionCode = 1
        versionName = "1.0.0"
    }
}
```

**compileSdk = 34**: Compile against latest Android APIs
**minSdk = 21**: Supports devices running Android 5.0+
**targetSdk = 34**: Target latest Android version

### Why These Values?
- minSdk 21 provides broad device compatibility
- compileSdk 34 ensures latest features available
- singleTask launch mode prevents duplicate playback

---

## gradle.properties - Gradle System Properties

**Location**: `android/gradle.properties`

```properties
org.gradle.jvmargs=-Xmx4096m
android.useAndroidX=true
android.enableJetifier=true
android.defaultConfig.minSdkVersion=21
```

**org.gradle.jvmargs=-Xmx4096m**: Allocate 4GB RAM to Gradle (for large builds)
**android.useAndroidX=true**: Use AndroidX libraries (modern, required)
**android.enableJetifier=true**: Convert old Android Support libs to AndroidX

---

## Main.dart - Application Setup

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DirectFlowPlayerApp());
}
```

**ensureInitialized()**: Required before using async operations
**MultiProvider**: Wraps app with state management providers

### Route Generation

```dart
static Route<dynamic> _generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case '/player':
      final args = settings.arguments as Map<String, dynamic>;
      return MaterialPageRoute(
        builder: (_) => PlayerScreen(
          url: args['url'] ?? '',
          isLocalFile: args['isLocalFile'] ?? false,
        ),
      );
    default:
      return MaterialPageRoute(builder: (_) => const HomeScreen());
  }
}
```

Handles named route navigation with parameters.

---

## DeepLinkProvider Configuration

```dart
final AppLinks _appLinks = AppLinks();

void _setupDeepLinkListener() {
  _appLinks.uriLinkStream.listen(
    (Uri uri) {
      _handleDeepLink(uri);
    },
  );
}

void _handleDeepLink(Uri uri) {
  if (uri.scheme == 'myplayer' && uri.host == 'play') {
    final videoUrl = uri.queryParameters['url'];
    // Navigate to player
  }
}
```

**Scheme Check**: Verifies URL starts with `myplayer://`
**Host Check**: Verifies host is `play`
**Query Parameter**: Extracts `url` parameter

### Expected Deep Link Format

```
myplayer://play?url=<URL>
```

Example:
```
myplayer://play?url=https://example.com/video.mp4
myplayer://play?url=file:///storage/downloads/video.mp4
```

---

## DownloadManagerProvider Configuration

### Download Directory

```dart
final dir = await getApplicationDocumentsDirectory();
final videosDir = Directory('${dir.path}/videos');
```

**App Documents Directory**: `/data/data/com.example.direct_flow_player/documents/`
**Videos Subdirectory**: `.../documents/videos/`

### Progress Tracking

```dart
dio.download(
  url,
  filePath,
  onReceiveProgress: (received, total) {
    final progress = (received / total) * 100;
    _downloadProgress[id] = progress;
  },
)
```

**Calculation**: (bytes_received / total_bytes) * 100 = percentage

### Cancel Token

```dart
final cancelToken = CancelToken();
_cancelTokens[id] = cancelToken;

// Later, to cancel:
cancelToken.cancel('Download cancelled by user');
```

---

## PlayerScreen Configuration

### Media Initialization

```dart
MediaKit.ensureInitialized();
final media = Media(widget.url);
await player.open(media);
await player.play();
```

**ensureInitialized()**: One-time initialization of media_kit
**Media**: Represents a playable source (URL or file path)
**player.open()**: Load the media
**player.play()**: Start playback

### Buffering Listener

```dart
player.bufferingProgress.listen((value) {
  setState(() {
    _isBuffering = value < 100;
  });
});
```

**bufferingProgress**: Stream of buffering percentage (0-100)
**_isBuffering**: True while buffering < 100%

---

## HomeScreen Configuration

### Tabs Definition

```dart
DefaultTabController(
  length: 2,
  child: Column(
    children: [
      TabBar(
        tabs: const [
          Tab(text: 'Play Now'),  // Manual URL input
          Tab(text: 'Library'),   // Downloaded videos
        ],
      ),
```

### URL Input Validation

```dart
void _playFromUrl() {
  final url = _urlController.text.trim();
  if (url.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Please enter a valid URL')),
    );
    return;
  }
  // Proceed with playback
}
```

Validates URL is not empty before attempting playback.

---

## DownloadScreen Configuration

### File Name Processing

```dart
final fileName = name.endsWith('.mp4') ? name : '$name.mp4';
```

Auto-appends `.mp4` extension if user doesn't provide one.

### Progress Display

```dart
LinearProgressIndicator(
  value: progress / 100,  // 0.0 to 1.0
  minHeight: 8.0,
)
```

Progress indicator expects value from 0.0 to 1.0 (divide percentage by 100).

---

## Asset Configuration (pubspec.yaml)

```yaml
flutter:
  uses-material-design: true
  
  assets:
    - assets/
  
  fonts:
    - family: Roboto
      fonts:
        - asset: assets/fonts/Roboto-Regular.ttf
        - asset: assets/fonts/Roboto-Bold.ttf
          weight: 700
```

**assets/**: Directory for images, data files
**fonts/**: Directory for custom fonts
**uses-material-design**: Enable Material Design icons

---

## Environment Variables

No environment variables are strictly required. However, you can set:

```bash
export FLUTTER_ROOT=/path/to/flutter
export ANDROID_SDK_ROOT=/path/to/android-sdk
export JAVA_HOME=/path/to/jdk
```

Flutter auto-detects these, but explicit setting helps in CI/CD.

---

## Version Control (.gitignore)

Key patterns ignored:
```
build/              # Build output
.dart_tool/         # Dart tool cache
*.apk               # APK files
.gradle/            # Gradle cache
.idea/              # IDE settings
```

These prevent committing large/generated files.

---

## Analysis Options (analysis_options.yaml)

```yaml
include: package:flutter_lints/flutter.yaml

linter:
  rules:
    - avoid_empty_else
    - avoid_print
    - cancel_subscriptions
```

Enforces code quality standards. Update to match your team's standards.

---

## Important Configuration Notes

### Never Modify
- `media_kit_libs_video` version
- `minSdk` below 21 (breaks compatibility)
- Android namespace package name (breaks signing)

### Often Customized
- `targetSdk` (update yearly with Android releases)
- `compileSdk` (match targetSdk)
- App colors/branding in theme
- Download directory path
- Custom scheme (`myplayer://`)

### Performance Tuning

**For Slower Devices**:
- Lower `compileSdk` if needed (keep minSdk 21)
- Enable ProGuard in release builds
- Profile with `flutter run --profile`

**For Large Downloads**:
- Increase `org.gradle.jvmargs` to 6GB: `-Xmx6g`
- Monitor device storage space

---

## Configuration Checklist

Before deploying:

- [ ] minSdk is 21+
- [ ] targetSdk matches compileSdk
- [ ] AndroidManifest.xml has all 4 permissions
- [ ] media_kit is 1.0.0+
- [ ] chewie is 1.7.0+
- [ ] Custom scheme is "myplayer"
- [ ] App namespace is unique
- [ ] No hardcoded URLs in code
- [ ] Error handling in place for network failures
- [ ] Permission handling implemented

---

**For more details, see [BUILD_GUIDE.md](BUILD_GUIDE.md) and [TESTING_GUIDE.md](TESTING_GUIDE.md).**
