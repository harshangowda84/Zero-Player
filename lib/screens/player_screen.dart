import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import '../providers/watch_history_provider.dart';

/// PlayerScreen widget that handles video playback with media_kit
/// Accepts either a direct URL or a local file path
class PlayerScreen extends StatefulWidget {
  final String url;
  final bool isLocalFile;
  final String? videoTitle;

  const PlayerScreen({
    Key? key,
    required this.url,
    this.isLocalFile = false,
    this.videoTitle,
  }) : super(key: key);

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final player = Player();
  late final controller = VideoController(player);
  bool _historyTracked = false;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      // Open the media (URL or local file)
      await player.open(Media(widget.url), play: true);

      // Track in watch history
      if (!_historyTracked) {
        _historyTracked = true;
        _trackWatchHistory();
      }

      // Force landscape orientation
      _setLandscapeMode();
    } catch (e) {
      debugPrint('Error initializing player: $e');
      _showErrorDialog('Failed to load video: $e');
    }
  }

  void _trackWatchHistory() {
    final historyProvider = context.read<WatchHistoryProvider>();
    final title = widget.videoTitle ?? 'Video';
    historyProvider.addToHistory(
      title: title,
      url: widget.url,
    );
  }

  void _setLandscapeMode() {
    // This would require additional setup with SystemChrome
    // For now, we recommend configuring in MainActivity.kt
    debugPrint('Landscape mode should be enforced');
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Playback Error'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop(); // Go back to home
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Video Player
          Video(
            controller: controller,
          ),

          // Close button (top-left)
          Positioned(
            top: 16.0,
            left: 16.0,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  shape: BoxShape.circle,
                ),
                padding: const EdgeInsets.all(8.0),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24.0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
