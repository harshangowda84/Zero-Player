# DirectFlow Player - Testing Guide

## Pre-Testing Setup

1. **Ensure Device/Emulator Ready**:
   ```bash
   flutter devices
   ```
   You should see at least one connected device or emulator.

2. **Install App**:
   ```bash
   flutter run
   ```

3. **Have Test URLs Ready**:
   ```
   https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4
   https://commondatastorage.googleapis.com/gtv-videos-library/sample/ElephantsDream.mp4
   ```

---

## Phase 1 Testing: Environment & Permissions

### Test 1.1 - App Launch Without Crash ✅
**Test**:
1. Run `flutter run`
2. App should open to HomeScreen

**Expected Results**:
- No crash on startup
- HomeScreen displays with two tabs: "Play Now" and "Library"
- media_kit initialized properly

**If Fails**:
```bash
flutter clean
flutter pub get
flutter run
```

### Test 1.2 - Permissions Configured ✅
**Test**:
1. In running app, try to download and save a video
2. App should request storage permissions (if first time)
3. Grant permissions when prompted

**Expected Results**:
- No crashes during permission request
- App accepts permission grant gracefully
- Download proceeds without issues

**Debug**:
```bash
# Grant permissions manually if needed
adb shell pm grant com.example.direct_flow_player android.permission.WRITE_EXTERNAL_STORAGE
adb shell pm grant com.example.direct_flow_player android.permission.READ_EXTERNAL_STORAGE
```

### Test 1.3 - Custom Scheme Registered ✅
**Test**:
Run this adb command (app must be running):
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4"
```

**Expected Results**:
- App comes to foreground
- PlayerScreen opens automatically
- Video starts playing
- No "App not found" error

**If Fails**:
- Check AndroidManifest.xml intent filter
- Verify `android:scheme="myplayer"`
- Restart app and try again

---

## Phase 2 Testing: Video Player

### Test 2.1 - Play from URL ✅
**Test**:
1. In Play Now tab, paste URL (see test URLs above)
2. Tap "Play Video"

**Expected Results**:
- PlayerScreen opens
- Video loads (may take 2-5 seconds)
- Video plays smoothly with controls
- Close button (X) visible in top-left corner

**Video Controls Should Work**:
- Play/Pause button
- Seek bar (drag to jump)
- Duration display
- Fullscreen button (if implemented)

### Test 2.2 - Buffering Display ✅
**Test**:
1. Play a large video (~100MB+)
2. Watch loading behavior

**Expected Results**:
- Circular loading spinner appears during buffering
- Spinner disappears when video is ready
- No crashes during buffering
- Video resumes smoothly

### Test 2.3 - Error Handling ✅
**Test Case A - Invalid URL**:
1. Enter: `https://invalid.fake.url/video.mp4`
2. Tap "Play Video"

**Expected Results**:
- Error dialog appears with message
- Tap "Close" button
- Back to HomeScreen safely

**Test Case B - Timeout**:
1. Try to play video with no internet
2. Wait 10+ seconds

**Expected Results**:
- No crash
- Either error message or timeout handled gracefully

### Test 2.4 - Landscape Mode ✅
**Test**:
1. Start playing a video
2. Rotate device to landscape
3. If orientation lock is OFF in device settings, screen should rotate

**Expected Results**:
- Video player adjusts to full landscape
- Controls remain visible
- Video fills screen properly
- Rotate back to portrait when done

---

## Phase 3 Testing: Deep Linking

### Test 3.1 - Deep Link Launch (Primary Test) ✅
**Test**:
1. Ensure app is NOT running or in background
2. Run this command:
   ```bash
   adb shell am start -a android.intent.action.VIEW \
     -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4"
   ```

**Expected Results**:
- App launches from scratch
- PlayerScreen appears automatically
- Video begins playing
- No HomeScreen shown first

### Test 3.2 - Deep Link with Running App ✅
**Test**:
1. App is already running (in HomeScreen)
2. Run same adb command as Test 3.1

**Expected Results**:
- App comes to foreground (no launch)
- PlayerScreen replaces HomeScreen
- Video plays immediately

### Test 3.3 - Deep Link with Different URLs ✅
**Test**:
Run with different video URLs:
```bash
adb shell am start -a android.intent.action.VIEW \
  -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/ElephantsDream.mp4"
```

**Expected Results**:
- Each URL is handled correctly
- Video changes based on URL parameter
- Player transitions smoothly

### Test 3.4 - Invalid Deep Link Handling ✅
**Test Case A - No URL Parameter**:
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play"
```

**Expected Results**:
- App opens to HomeScreen (no crash)
- Nothing plays (no URL provided)
- Debug log shows: "No URL parameter found"

**Test Case B - Empty URL**:
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url="
```

**Expected Results**:
- App opens safely
- No error dialog (graceful handling)
- HomeScreen displayed

### Test 3.5 - Website Integration Simulation ✅
**Test**:
1. Create this HTML file locally with proper URL:
   ```html
   <a href="myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4">
     Play in DirectFlow App
   </a>
   ```
2. Open in Android browser
3. Tap the link

**Expected Results**:
- App launches
- Video plays automatically
- No app selection dialog (if scheme registered correctly)

---

## Phase 4 Testing: Download Manager

### Test 4.1 - Basic Download ✅
**Test**:
1. Go to **Play Now** tab → "Download Video" button
2. Paste URL: `https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4`
3. File name: `big-buck-bunny`
4. Tap "Start Download"

**Expected Results**:
- Download Screen shows DownloadScreen with progress
- Progress bar appears and updates
- Percentage increments from 0% to 100%
- Success message appears
- Download returns to 0% after completion

**Duration**:
- Small video (~5MB): 5-10 seconds
- Large video (~50MB): 30-60 seconds (depends on internet)

### Test 4.2 - Download Progress Display ✅
**Test**:
1. Start a large download (50MB+)
2. Watch progress bar

**Expected Results**:
- Progress bar shows real-time percentage
- Values increment smoothly: 5%, 10%, 25%, 50%, 75%, 100%
- No jumps or inconsistencies
- Progress label updates continuously

### Test 4.3 - Cancel Download ✅
**Test**:
1. Start large download
2. After 30%, tap "Cancel Download"

**Expected Results**:
- Download stops immediately
- Progress resets to 0%
- "Start Download" button reappears
- Partial file is deleted (or not added to library)

### Test 4.4 - Library Display ✅
**Test**:
1. Complete 2-3 downloads
2. Go to **Library** tab

**Expected Results**:
- All downloaded videos are listed
- Each shows: filename, file size (in MB)
- Each has a Play button (▶️)
- Each has a Delete button (🗑️)
- "No Downloaded Videos" message only shows when library is empty

### Test 4.5 - Play Downloaded Video ✅
**Test**:
1. Go to Library tab
2. Tap Play button on a downloaded video

**Expected Results**:
- PlayerScreen opens
- Video plays from local file (instant, no buffering)
- Same controls work as online playback
- Can seek instantly (no buffering needed)

### Test 4.6 - Delete Downloaded Video ✅
**Test**:
1. Video in Library
2. Tap Delete button (🗑️)

**Expected Results**:
- Video removed from Library list immediately
- File deleted from device storage
- No error messages
- Library updates in real-time

### Test 4.7 - Storage Persistence ✅
**Test**:
1. Download 2 videos
2. Close app completely
3. Reopen app
4. Go to Library tab

**Expected Results**:
- Both downloaded videos still appear
- No need to re-download
- App remembers downloads across sessions
- Metadata (filename, size, date) preserved

### Test 4.8 - Insufficient Storage ✅
**Test**:
1. Fill device storage almost completely
2. Try to download a video

**Expected Results**:
- Download fails gracefully (not a crash)
- Error message shown: "Download failed"
- App remains stable and functional
- User can retry after freeing space

---

## Success Criteria Summary

| Phase | Component | Min Success | Status |
|-------|-----------|------------|--------|
| 1 | App Launch | No crash | ✅ |
| 1 | Permissions | Requestable | ✅ |
| 1 | Custom Scheme | Registered | ✅ |
| 2 | Player | Plays videos | ✅ |
| 2 | Buffering | Shows spinner | ✅ |
| 2 | Controls | All functional | ✅ |
| 3 | Deep Link | Auto-launches | ✅ |
| 3 | URL Parse | Extracts param | ✅ |
| 3 | Invalid URLs | Graceful handle | ✅ |
| 4 | Download | Completes | ✅ |
| 4 | Progress | Shows 0-100% | ✅ |
| 4 | Library | Lists files | ✅ |
| 4 | Persistence | Survives restart | ✅ |

---

## Troubleshooting Test Failures

### App Crashes on Launch
```bash
flutter clean
flutter pub get
flutter run
# Check console for error logs
flutter logs
```

### Videos Don't Play
- Verify media_kit is 1.0.0+ in pubspec.yaml
- Check internet connection
- Try different video URL
- Check device doesn't have old APK cached

### Deep Links Don't Work
- Verify AndroidManifest.xml has `<data android:scheme="myplayer" />`
- Try: `adb shell pm clear com.example.direct_flow_player` 
- Reinstall app: `flutter run`

### Downloads Fail
- Check device storage space: `adb shell df`
- Verify internet connection
- Check WRITE_EXTERNAL_STORAGE permission granted
- Try smaller file first

### Library Shows Old Files
- Delete app data: `adb shell pm clear com.example.direct_flow_player`
- Re-run app

---

## Performance Metrics to Monitor

During testing, pay attention to:

| Metric | Expected | Note |
|--------|----------|------|
| Startup Time | < 3 seconds | Time to HomeScreen |
| First Frame | < 2 seconds | Time to video visible |
| Buffering Delay | < 1 second | For network videos |
| Download Speed | Device network speed | Should match your internet |
| Memory Usage | < 200MB | Check with `adb shell dumpsys meminfo` |

---

## Testing Checklist

Copy and paste into your testing notes:

```
PHASE 1 TESTS:
□ App launches without crash
□ HomeScreen displays with tabs
□ Permissions dialog appears (first run)
□ Permissions grant accepted

PHASE 2 TESTS:
□ Play from URL in Play Now tab
□ Video plays with controls
□ Buffering spinner visible
□ Invalid URL shows error
□ Close button works
□ Landscape mode works (if orientation auto)

PHASE 3 TESTS:
□ Deep link launch works (adb command)
□ Deep link with running app works
□ Different URLs handled correctly
□ Invalid deep links don't crash
□ Website HTML link simulation works

PHASE 4 TESTS:
□ Download starts and completes
□ Progress bar shows 0-100%
□ Downloaded video in Library
□ Play downloaded video from Library
□ Delete video removes it
□ Download persists after app restart
```

---

## Final Quality Check

Before considering the project "done", verify:

- ✅ All 13 test scenarios pass
- ✅ No crashes in any scenario
- ✅ Performance is smooth (no lag)
- ✅ UI is responsive
- ✅ Network errors handled gracefully
- ✅ Storage errors handled gracefully
- ✅ Memory doesn't leak (check after 30+ min of use)

---

**Ready to test? Start with [QUICK_START.md](QUICK_START.md) for a 5-minute overview!**
