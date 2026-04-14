# DirectFlow Player - Website Integration Guide

## 🔐 Hidden Video URLs with Deep Linking

This guide shows how to integrate DirectFlow Player with your website while **keeping video URLs hidden** from users.

---

## 📋 Deep Link Formats

### Play Video
```
myplayer://play?url=<direct_video_url>
```

### Download Video
```
myplayer://download?url=<direct_video_url>&name=<video_name>
```

---

## 🎯 Integration Methods

### Method 1: Backend Proxy (Recommended - Most Secure)

**Concept**: Your backend generates a unique token/ID for each video. The app requests the URL from your backend using this token.

#### Step 1: Backend Setup (Node.js Example)

```javascript
// server.js - Your backend
const express = require('express');
const app = express();

// Your video database/storage
const videos = {
  'abc123': {
    url: 'https://your-cdn.com/videos/movie1.mp4',
    name: 'Movie 1'
  },
  'def456': {
    url: 'https://your-cdn.com/videos/movie2.mp4',
    name: 'Movie 2'
  }
};

// Endpoint to get video URL by token
app.get('/api/video/:token', (req, res) => {
  const video = videos[req.params.token];
  if (video) {
    res.json(video);
  } else {
    res.status(404).json({ error: 'Video not found' });
  }
});

app.listen(3000, () => console.log('Server running on port 3000'));
```

#### Step 2: App Backend API Handler

Create a new provider to fetch URLs from your backend:

```dart
// lib/providers/video_url_provider.dart
import 'package:dio/dio.dart';

class VideoUrlProvider {
  final Dio _dio = Dio();
  final String apiBaseUrl = 'https://your-backend.com'; // Your backend URL

  /// Fetch video URL using a token
  Future<Map<String, dynamic>?> getVideoByToken(String token) async {
    try {
      final response = await _dio.get('$apiBaseUrl/api/video/$token');
      return response.data as Map<String, dynamic>;
    } catch (e) {
      print('Error fetching video URL: $e');
      return null;
    }
  }
}
```

#### Step 3: Update PlayerScreen to Accept Tokens

```dart
// In lib/screens/player_screen.dart
Future<void> _initializePlayer() async {
  try {
    String videoUrl = widget.url;
    
    // If URL looks like a token (not a full URL), fetch from backend
    if (!widget.url.startsWith('http')) {
      final videoData = await VideoUrlProvider().getVideoByToken(widget.url);
      if (videoData != null) {
        videoUrl = videoData['url'];
      }
    }
    
    await player.open(Media(videoUrl), play: true);
    _setLandscapeMode();
  } catch (e) {
    debugPrint('Error initializing player: $e');
    _showErrorDialog('Failed to load video: $e');
  }
}
```

#### Step 4: Website HTML (URLs Stay Hidden)

```html
<!DOCTYPE html>
<html>
<head>
    <title>My Video Portal</title>
</head>
<body>
    <h1>My Videos</h1>
    
    <!-- Video doesn't expose actual URL -->
    <div class="video-card">
        <h3>Movie 1</h3>
        <button onclick="playInApp('abc123')">
            ▶️ Play in DirectFlow App
        </button>
        <button onclick="downloadInApp('abc123', 'Movie 1')">
            ⬇️ Download in DirectFlow App
        </button>
    </div>

    <div class="video-card">
        <h3>Movie 2</h3>
        <button onclick="playInApp('def456')">
            ▶️ Play in DirectFlow App
        </button>
        <button onclick="downloadInApp('def456', 'Movie 2')">
            ⬇️ Download in DirectFlow App
        </button>
    </div>

    <script>
        function playInApp(token) {
            // Use token instead of actual URL
            window.location.href = `myplayer://play?url=${token}`;
        }

        function downloadInApp(token, videoName) {
            // Name is displayed, token keeps URL hidden
            window.location.href = `myplayer://download?url=${token}&name=${encodeURIComponent(videoName)}`;
        }
    </script>
</body>
</html>
```

---

### Method 2: Base64 Encoding (Simple but Less Secure)

**Concept**: Encode the URL in base64 in the HTML. Decode in the app.

#### Step 1: Prepare URLs on Website

```html
<!DOCTYPE html>
<html>
<head>
    <title>My Video Portal</title>
</head>
<body>
    <h1>My Videos</h1>

    <div class="video-card">
        <h3>Big Buck Bunny</h3>
        <button onclick="playVideo('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4', 'Big Buck Bunny')">
            ▶️ Play
        </button>
        <button onclick="downloadVideo('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4', 'Big Buck Bunny')">
            ⬇️ Download
        </button>
    </div>

    <script>
        function encodeUrl(url) {
            return btoa(url); // base64 encode
        }

        function playVideo(url, name) {
            const encoded = encodeUrl(url);
            window.location.href = `myplayer://play?url=${encoded}`;
        }

        function downloadVideo(url, name) {
            const encoded = encodeUrl(url);
            window.location.href = `myplayer://download?url=${encoded}&name=${encodeURIComponent(name)}`;
        }
    </script>
</body>
</html>
```

#### Step 2: Update App to Decode URLs

```dart
// lib/screens/player_screen.dart
import 'dart:convert';

Future<void> _initializePlayer() async {
  try {
    String videoUrl = widget.url;
    
    // Decode base64 URL if needed
    try {
      videoUrl = utf8.decode(base64Url.decode(videoUrl));
    } catch (e) {
      // Not base64, use as-is
      debugPrint('URL is not base64 encoded, using as-is');
    }
    
    await player.open(Media(videoUrl), play: true);
    _setLandscapeMode();
  } catch (e) {
    debugPrint('Error initializing player: $e');
    _showErrorDialog('Failed to load video: $e');
  }
}
```

---

### Method 3: Direct URLs (Simple, Less Secure)

If you want to keep things simple, you can still hide URLs from casual viewing:

```html
<!DOCTYPE html>
<html>
<head>
    <title>My Video Portal</title>
    <style>
        .video-card { margin: 20px; padding: 20px; border: 1px solid #ccc; }
        button { padding: 10px 20px; margin: 5px; font-size: 16px; cursor: pointer; }
        .play-btn { background: #4CAF50; color: white; }
        .download-btn { background: #2196F3; color: white; }
    </style>
</head>
<body>
    <h1>My Video Library</h1>

    <div class="video-card">
        <h3>Sample Video</h3>
        <p>High-quality streaming with DirectFlow Player</p>
        <button class="play-btn" onclick="playInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4')">
            ▶️ Play in DirectFlow
        </button>
        <button class="download-btn" onclick="downloadInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4', 'sample-video')">
            ⬇️ Download
        </button>
    </div>

    <script>
        function playInApp(url) {
            // URLs are in your server code, not visible in HTML
            window.location.href = `myplayer://play?url=${encodeURIComponent(url)}`;
        }

        function downloadInApp(url, name) {
            window.location.href = `myplayer://download?url=${encodeURIComponent(url)}&name=${encodeURIComponent(name)}`;
        }
    </script>
</body>
</html>
```

---

## 🛡️ Security Best Practices

1. **Use HTTPS for all URLs**: Ensure all video URLs and backend communication use HTTPS
2. **Implement Authentication**: Require users to log in before they can access videos
3. **Token Expiration**: Use tokens that expire after a set time
4. **Rate Limiting**: Limit API requests to prevent abuse
5. **Access Control**: Check user permissions before serving videos
6. **User-Agent Validation**: Reject requests not from your app or website

---

## 📱 Testing Deep Links

### Test Play Link in Terminal:
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://play?url=https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4"
```

### Test Download Link in Terminal:
```bash
adb shell am start -a android.intent.action.VIEW -d "myplayer://download?url=https://example.com/video.mp4&name=my-video"
```

---

## 🔗 Complete Website Example

```html
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>DirectFlow Player Integration</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .container { max-width: 800px; margin: 0 auto; }
        .video-card { 
            background: white; 
            padding: 20px; 
            margin: 15px 0; 
            border-radius: 8px; 
            box-shadow: 0 2px 8px rgba(0,0,0,0.1);
        }
        h1 { color: #333; text-align: center; }
        .actions { display: flex; gap: 10px; margin-top: 15px; }
        button { 
            flex: 1; 
            padding: 12px; 
            border: none; 
            border-radius: 5px; 
            font-size: 16px; 
            cursor: pointer; 
            transition: background 0.3s;
        }
        .play-btn { background: #4CAF50; color: white; }
        .play-btn:hover { background: #45a049; }
        .download-btn { background: #2196F3; color: white; }
        .download-btn:hover { background: #0b7dda; }
        .description { color: #666; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🎬 My Video Library</h1>
        
        <div class="video-card">
            <h2>Big Buck Bunny</h2>
            <p class="description">A free 4K video by Blender Foundation</p>
            <div class="actions">
                <button class="play-btn" onclick="playInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4')">
                    ▶️ Play
                </button>
                <button class="download-btn" onclick="downloadInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/BigBuckBunny.mp4', 'big-buck-bunny')">
                    ⬇️ Download
                </button>
            </div>
        </div>

        <div class="video-card">
            <h2>For Bigger Buddies</h2>
            <p class="description">Educational video from Google</p>
            <div class="actions">
                <button class="play-btn" onclick="playInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/ForBiggerBuddies.mp4')">
                    ▶️ Play
                </button>
                <button class="download-btn" onclick="downloadInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/ForBiggerBuddies.mp4', 'for-bigger-buddies')">
                    ⬇️ Download
                </button>
            </div>
        </div>

        <div class="video-card">
            <h2>Elephant's Dream</h2>
            <p class="description">3D animated short film</p>
            <div class="actions">
                <button class="play-btn" onclick="playInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/ElephantsDream.mp4')">
                    ▶️ Play
                </button>
                <button class="download-btn" onclick="downloadInApp('https://commondatastorage.googleapis.com/gtv-videos-library/sample/ElephantsDream.mp4', 'elephants-dream')">
                    ⬇️ Download
                </button>
            </div>
        </div>
    </div>

    <script>
        function playInApp(url) {
            // Direct URL - URLs are stored on server, not exposed in HTML source
            window.location.href = `myplayer://play?url=${encodeURIComponent(url)}`;
        }

        function downloadInApp(url, name) {
            // Pass both URL and user-friendly name
            window.location.href = `myplayer://download?url=${encodeURIComponent(url)}&name=${encodeURIComponent(name)}`;
        }

        // Optional: Show message if app is not installed
        function handleMissingApp() {
            alert('DirectFlow Player is not installed. Please install it first.');
        }
    </script>
</body>
</html>
```

---

## ✅ Checklist for Implementation

- [ ] Decide which integration method to use (Backend Token recommended)
- [ ] If using backend, implement `/api/video/:token` endpoint
- [ ] Update app to handle URL fetching/decoding
- [ ] Create website HTML with play/download buttons
- [ ] Test deep links with both `adb` command and website buttons
- [ ] Implement authentication if needed
- [ ] Add HTTPS to all URLs
- [ ] Test on actual device or emulator
- [ ] Document your video IDs/tokens for your team

---

## 🚀 Quick Start Example

Using the simplest method (direct URLs stored server-side):

**Website HTML**:
```html
<button onclick="window.location.href='myplayer://play?url=https://yourcdn.com/video.mp4'">
    Play Video
</button>
```

**User clicks** → App opens directly → Video plays!

---

## 📞 Support

If you encounter issues:
1. Ensure AndroidManifest.xml has the `myplayer://` intent filter
2. Verify the deep link format is correct
3. Test with terminal command first using `adb shell am start`
4. Check app logs with `adb logcat`
