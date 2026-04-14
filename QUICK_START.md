# DirectFlow Player - Quick Start

Get up and running in 5 minutes!

## 1️⃣ Setup (1 minute)
```bash
cd DirectFlowPlayer
flutter pub get
```

## 2️⃣ Run App (1 minute)
```bash
flutter run
```

## 3️⃣ Test Play Now (1 minute)
- App opens → "Play Now" tab
- Paste: `https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4`
- Tap "Play Video"
- ✅ Video plays with controls

## 4️⃣ Test Deep Link (1 minute)
In terminal (with emulator/device running):
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4"
```
✅ App pops up and plays video automatically

## 5️⃣ Test Download (1 minute)
- Tap "Download Video"
- Paste same URL
- Name: "my-test-video"
- Tap "Start Download"
- Wait for completion
- Go to "Library" tab
- ✅ Video appears, tap to play

## ✅ Success Indicators

- [ ] App starts without crashes
- [ ] Videos play smoothly (media_kit initialized)
- [ ] Buffering spinner appears on large videos
- [ ] Deep link opens app + starts playback instantly
- [ ] Download shows progress 0-100%
- [ ] Downloaded videos play from Library

## 🚨 If Something Breaks

**App won't start:**
```bash
flutter clean
flutter pub get
flutter run
```

**No video playback:**
- Check media_kit in pubspec.yaml (must be 1.0.0+)
- Verify url is a direct video link (.mp4, .mkv, etc.)

**Deep links don't work:**
```bash
# Check manifest is correct, then test:
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=test.mp4"
```

**Download fails:**
- Check device has space
- Verify internet connection
- Ensure permissions granted in Android

## 📖 Full Documentation

- **Features & Usage**: See [README.md](README.md)
- **Build & Deploy**: See [BUILD_GUIDE.md](BUILD_GUIDE.md)
- **Architecture**: See `/lib` directory structure

## 🎬 Test Video URLs

Feel free to use these:
```
https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4
https://commondatastorage.googleapis.com/gtv-videos-library/sample/ForBiggerBuddies.mp4
https://commondatastorage.googleapis.com/gtv-videos-library/sample/ForBiggerJoyrides.mp4
```

---

**Time to first run: ~5 minutes** ⏱️

Enjoy! 🚀
