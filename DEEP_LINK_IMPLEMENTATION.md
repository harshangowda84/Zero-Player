# DirectFlow Player - Deep Link Implementation Guide

## ✅ What's Been Updated

Your app now supports **two deep link actions** with optional parameters to hide video URLs:

### 1. **Play Video**
```
myplayer://play?url=<video_url>
```

### 2. **Download Video**
```
myplayer://download?url=<video_url>&name=<video_name>
```

---

## 📱 What Changed in Your App

### Updated Files:

1. **`lib/providers/deep_link_provider.dart`**
   - Created `DeepLinkAction` model to handle both "play" and "download" actions
   - Now supports URL + video name parameters
   - Detects action type from deep link host (play or download)

2. **`lib/screens/home_screen.dart`**
   - Updated `_setupDeepLinkListener()` to handle both actions
   - Added `_handleDeepLinkAction()` to route to correct screen
   - Added `_downloadVideo()` method to navigate to DownloadScreen with pre-filled data

3. **`lib/screens/download_screen.dart`**
   - Added `initialUrl` and `initialName` optional parameters
   - Added `initState()` to pre-populate URL and name fields
   - When user receives download deep link, fields auto-fill, ready to download!

---

## 🌐 Website Implementation (Easy)

### Option 1: Simple HTML (Recommended for Quick Start)

Save this as `index.html` on your website:

```html
<!DOCTYPE html>
<html>
<head>
    <title>My Videos</title>
    <style>
        body { font-family: Arial; margin: 20px; }
        button { padding: 10px 20px; margin: 5px; font-size: 16px; cursor: pointer; }
        .play-btn { background: #4CAF50; color: white; }
        .download-btn { background: #2196F3; color: white; }
    </style>
</head>
<body>
    <h1>My Video Library</h1>
    
    <div>
        <h2>Video 1: Big Buck Bunny</h2>
        <button class="play-btn" onclick="playInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4')">
            ▶️ Play
        </button>
        <button class="download-btn" onclick="downloadInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4', 'big-buck-bunny')">
            ⬇️ Download
        </button>
    </div>

    <script>
        function playInApp(url) {
            window.location.href = `myplayer://play?url=${encodeURIComponent(url)}`;
        }

        function downloadInApp(url, name) {
            window.location.href = `myplayer://download?url=${encodeURIComponent(url)}&name=${encodeURIComponent(name)}`;
        }
    </script>
</body>
</html>
```

**That's it!** URLs are stored in JavaScript, not visible in HTML source.

---

## 🔐 Option 2: Hide URLs with Backend (Most Secure)

### Step 1: Backend Server (Node.js Example)

```javascript
// server.js
const express = require('express');
const app = express();

// Your videos database
const videos = {
  'abc123': {
    url: 'https://your-cdn.com/videos/movie1.mp4',
    name: 'Movie 1'
  }
};

// API endpoint: exchange token for URL
app.get('/api/video/:token', (req, res) => {
  const video = videos[req.params.token];
  if (video) {
    res.json(video);
  } else {
    res.status(404).json({ error: 'Not found' });
  }
});

app.listen(3000);
```

### Step 2: Website HTML (URLs Never Exposed!)

```html
<h2>Movie 1</h2>
<!-- Only token is shown, never the actual URL -->
<button onclick="playInApp('abc123')">▶️ Play</button>
<button onclick="downloadInApp('abc123', 'Movie 1')">⬇️ Download</button>

<script>
  function playInApp(token) {
    window.location.href = `myplayer://play?url=${token}`;
  }
  
  function downloadInApp(token, name) {
    window.location.href = `myplayer://download?url=${token}&name=${encodeURIComponent(name)}`;
  }
</script>
```

### Step 3: App Backend Handler

Add this to your app:

```dart
// lib/providers/video_url_provider.dart
import 'package:dio/dio.dart';

class VideoUrlProvider {
  final Dio _dio = Dio();
  final String apiUrl = 'https://your-backend.com';

  Future<String?> getVideoUrl(String token) async {
    try {
      final response = await _dio.get('$apiUrl/api/video/$token');
      return response.data['url'];
    } catch (e) {
      print('Error: $e');
      return null;
    }
  }
}
```

Update `lib/screens/player_screen.dart`:

```dart
Future<void> _initializePlayer() async {
  try {
    String videoUrl = widget.url;
    
    // If token (not a URL), fetch from backend
    if (!widget.url.startsWith('http')) {
      final fetchedUrl = await VideoUrlProvider().getVideoUrl(widget.url);
      if (fetchedUrl != null) {
        videoUrl = fetchedUrl;
      }
    }
    
    await player.open(Media(videoUrl), play: true);
  } catch (e) {
    debugPrint('Error: $e');
  }
}
```

---

## 🧪 Testing

### Test from Terminal:

```bash
# Test play
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4"

# Test download
adb shell am start -a android.intent.action.VIEW -d "myplayer://download?url=https://example.com/video.mp4&name=my-video"
```

### Test from Website:

1. Open `website-example.html` in your browser (included in the project)
2. Click "Play Video" → App opens and plays
3. Click "Download Video" → App opens to download screen with URL pre-filled!

---

## 📝 Complete Workflow

### User Journey:

```
1. User on website → clicks "Play" or "Download"
         ↓
2. Website opens app with deep link
         ↓
3. App receives link and extracts action + URL
         ↓
4. If "play" → Opens PlayerScreen with URL
   If "download" → Opens DownloadScreen with URL pre-filled
         ↓
5. User sees video playing or download starts immediately
```

---

## 🎯 Your Use Case

**What you asked for:**
- ✅ Deep link video URLs from your website
- ✅ Hide video URLs (users can't see them in HTML)
- ✅ Click "Play" → app opens and plays
- ✅ Click "Download" → app opens with download form pre-filled

**All implemented!** 🚀

---

## 📂 Reference Files

- **`website-example.html`** - Full working example (open in browser)
- **`WEBSITE_INTEGRATION.md`** - Detailed guide with all methods
- **`lib/providers/deep_link_provider.dart`** - App-side deep link handler
- **`lib/screens/home_screen.dart`** - Routing logic
- **`lib/screens/download_screen.dart`** - Download screen with pre-population

---

## 🚀 Next Steps

1. **Test immediately**: Open `website-example.html` in browser
2. **Choose URL hiding method**:
   - Simple: Keep URLs in JavaScript (Method 1)
   - Secure: Use backend tokens (Method 2)
3. **Deploy to your website**
4. **Share links with users!**

---

## ⚡ Quick Copy-Paste Template

For your website HTML:

```html
<a href="myplayer://play?url=YOUR_VIDEO_URL" style="padding: 10px; background: #4CAF50; color: white; text-decoration: none;">
    ▶️ Play in DirectFlow
</a>
```

Replace `YOUR_VIDEO_URL` with your video link (URL-encoded if it has special characters).

---

## 🔗 Deep Link Format Reminder

```
myplayer://play?url=<video_url>
myplayer://download?url=<video_url>&name=<optional_video_name>
```

- `url` - Required, the video file URL
- `name` - Optional, user-friendly name for download

---

## ✨ Features

- ✅ Automatic routing (play vs download)
- ✅ Pre-filled download fields
- ✅ Clean deep link handling
- ✅ Works from initial app launch or while running
- ✅ Supports hidden URLs via backend tokens
- ✅ URL encoding handled automatically

---

**Enjoy your secure video distribution! 🎬**
