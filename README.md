# DirectFlow Player - Flutter Implementation

A high-performance Android APK that plays direct video links via manual input or web deep links, featuring low-latency streaming and offline downloads.

## 🎯 Overview

DirectFlow Player is built with:
- **Framework**: Flutter (Android)
- **Video Engine**: media_kit (MPV-based, hardware-accelerated)
- **UI Controls**: chewie (Native-looking controls)
- **Networking**: dio for downloads
- **Deep Linking**: app_links for custom scheme support
- **State Management**: provider

## 📋 Project Structure

```
DirectFlowPlayer/
├── lib/
│   ├── main.dart                 # App entry point
│   ├── screens/
│   │   ├── home_screen.dart      # Home with deep link listener
│   │   ├── player_screen.dart    # Video player (media_kit)
│   │   └── download_screen.dart  # Download manager
│   └── providers/
│       ├── deep_link_provider.dart       # Deep link handling
│       └── download_manager_provider.dart # Download management
├── android/
│   ├── app/src/main/
│   │   └── AndroidManifest.xml   # Permissions & intent filters
│   └── gradle files
└── pubspec.yaml                  # Dependencies
```

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.0+ 
- Android SDK API 21+
- Gradle 8.0+

### Installation

1. **Navigate to project directory**:
   ```bash
   cd DirectFlowPlayer
   ```

2. **Get Flutter dependencies**:
   ```bash
   flutter pub get
   ```

3. **Build & run the APK**:
   ```bash
   flutter run
   ```

## 📱 Features

### Phase 1: Environment & Android Configuration ✅
- Custom scheme: `myplayer://`
- Android permissions configured (INTERNET, READ/WRITE_EXTERNAL_STORAGE)
- Intent filters for deep linking

### Phase 2: Core Video Engine & UI ✅
- **PlayerScreen**: Renders videos using media_kit
- **Buffering**: Visual loading spinner
- **Landscape Mode**: Auto-enforced during playback
- **Controls**: Native Chewie controls overlay

### Phase 3: Deep Link Listener ✅
- **Format**: `myplayer://play?url=<video_url>`
- **Automatic Launch**: App opens PlayerScreen directly with extracted URL
- **URL Parsing**: Safe extraction of query parameters

### Phase 4: Download Manager ✅
- **Download Feature**: Via dio with progress tracking
- **Progress UI**: Real-time percentage display (0-100%)
- **Library Tab**: Shows all downloaded videos
- **Local Playback**: Play downloads via PlayerScreen
- **Delete Option**: Remove unwanted downloads

## 🔗 Website Integration

Use this HTML structure to trigger the app from your website:

```html
<a href="myplayer://play?url=https://your-server.com/video.mp4" 
   style="padding: 10px; background: blue; color: white; border-radius: 5px; 
          text-decoration: none; display: inline-block;">
   Play in DirectFlow App
</a>
```

## ✅ Testing Checklist

- [ ] **No Crashes on Start**: Verify media_kit initializes in main()
- [ ] **Permissions**: App doesn't crash when writing to storage
- [ ] **Buffering**: Test with large .mkv/.mp4 links
- [ ] **Deep Link Test**: Run in terminal to test scheme:
  ```bash
  adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://test.com/video.mp4"
  ```
- [ ] **Download Feature**: Download works and shows progress
- [ ] **Library**: Downloaded files list and play correctly
- [ ] **Landscape Mode**: Forces landscape orientation during playback

## 🛠️ Troubleshooting

### App crashes on startup
- Check media_kit initialization in main.dart
- Ensure all dependencies are in pubspec.yaml
- Run `flutter clean` then `flutter pub get`

### No buffering display
- Verify PlayerScreen's _isBuffering listener
- Check media_kit buffering progress stream

### Deep links not working
- Verify custom scheme in AndroidManifest.xml: `android:scheme="myplayer"`
- Test with adb command provided above
- Ensure DeepLinkProvider is initialized in main.dart

### Download failures
- Check WRITE_EXTERNAL_STORAGE permission
- Verify URL is a direct link (not a web page)
- Check device storage space

### Can't find videos after download
- Check app's Documents directory: `/data/data/com.example.direct_flow_player/documents/videos/`
- Verify DownloadManagerProvider.getApplicationDocumentsDirectory()

## 📦 Key Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| media_kit | 1.0.0+ | High-perf video playback (MPV) |
| media_kit_video | 1.0.0+ | Video widget wrapper |
| chewie | 1.7.0+ | UI controls |
| dio | 5.3.0+ | HTTP downloads |
| app_links | 4.0.1+ | Deep linking |
| provider | 6.0.0+ | State management |

## 🎬 Usage Examples

### Play a Video (Manual Input)
```
1. Open app → Play Now tab
2. Paste URL: https://example.com/video.mp4
3. Tap "Play Video"
```

### Play via Deep Link (Website)
```
Click link: myplayer://play?url=https://example.com/video.mp4
App opens and starts playing automatically
```

### Download for Offline
```
1. Open app → Play Now tab
2. Tap "Download Video"
3. Enter URL and file name
4. Tap "Start Download"
5. View in Library tab when complete
```

## 🔐 Important Notes

⚠️ **Media Kit Performance**: If the AI/agent suggests using `video_player` library, decline and insist on `media_kit`. It provides:
- Better buffering control
- Hardware acceleration
- Superior performance on older devices
- Lower latency

## 📄 License

This project is part of the DirectFlow Player ecosystem.

## 🤝 Support

For issues or improvements, refer to the project documentation or contact the development team.
