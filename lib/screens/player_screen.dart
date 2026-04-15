import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:provider/provider.dart';
import '../providers/watch_history_provider.dart';
import '../utils/app_alerts.dart';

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
  Duration _videoDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    try {
      // Listen to playback state to track history only on successful playback
      _trackPlaybackState();

      // Open the media and start playing
      await player.open(Media(widget.url), play: true);
      debugPrint('Media opened and playback started: ${widget.url}');

      // Force landscape orientation
      _setLandscapeMode();
    } catch (e) {
      debugPrint('Error initializing player: $e');
      AppAlerts.showError(
        context,
        title: 'Playback Error',
        message: 'Failed to load video: $e',
      );
    }
  }

  /// Track playback state and only save to history when video plays successfully
  void _trackPlaybackState() {
    // Listen to duration stream to capture it as soon as it's available
    player.stream.duration.listen((duration) {
      if (mounted) {
        setState(() {
          _videoDuration = duration;
        });
        debugPrint('Video duration detected: ${duration.inSeconds}s');
      }
    });

    // Listen to position stream to continuously update watched duration
    player.stream.position.listen((position) {
      if (_historyTracked && mounted) {
        // Update watched duration every second
        final historyProvider = context.read<WatchHistoryProvider>();
        historyProvider.updateWatchedDuration(widget.url, position);
      }
    });

    // Listen to playlist state to detect when playback actually starts
    player.stream.playing.listen((isPlaying) {
      if (isPlaying && !_historyTracked) {
        // Video is now playing - track history after delay to ensure duration is loaded
        // Increase delay to 2 seconds to give more time for metadata to load
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && _historyTracked == false) {
            _trackWatchHistory();
          }
        });
      }
    });

    // Listen for playback errors
    player.stream.error.listen((error) {
      debugPrint('Playback error: $error');
      AppAlerts.showError(
        context,
        title: 'Playback Error',
        message: 'Error during playback: $error',
      );
    });
  }

  void _trackWatchHistory() {
    _historyTracked = true;
    final historyProvider = context.read<WatchHistoryProvider>();
    final title = widget.videoTitle ?? 'Video';
    
    // Get the current position from player
    final currentPosition = player.state.position;
    
    // Try multiple sources to get duration
    Duration totalDuration = Duration.zero;
    
    // First try the stream-captured duration
    if (_videoDuration != Duration.zero) {
      totalDuration = _videoDuration;
    } 
    // Then try player state duration
    else if (player.state.duration != Duration.zero) {
      totalDuration = player.state.duration;
    }
    
    // Track initial history with whatever we have
    historyProvider.addToHistory(
      title: title,
      url: widget.url,
      totalDuration: totalDuration,
      watchedDuration: currentPosition,
    );
    debugPrint('Video added to history: $title (${currentPosition.inSeconds}s / ${totalDuration.inSeconds}s)');
    
    // If duration is still zero, keep polling for it
    if (totalDuration == Duration.zero) {
      _pollForDuration(title);
    }
  }
  
  /// Poll for duration until it's available, then update history
  void _pollForDuration(String title, {int attempts = 0}) {
    if (attempts > 15) {
      debugPrint('Stopped polling for duration after 15 attempts');
      return;
    }
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        final duration = player.state.duration;
        if (duration != Duration.zero) {
          debugPrint('Duration found after ${attempts + 1} attempts: ${duration.inSeconds}s');
          // Update the most recent history item with the correct duration
          final historyProvider = context.read<WatchHistoryProvider>();
          historyProvider.updateLastItemDuration(duration);
        } else {
          // Keep polling
          _pollForDuration(title, attempts: attempts + 1);
        }
      }
    });
  }

  void _setLandscapeMode() {
    // This would require additional setup with SystemChrome
    // For now, we recommend configuring in MainActivity.kt
    debugPrint('Landscape mode should be enforced');
  }

  @override
  void dispose() {
    // Stop playback immediately
    try {
      player.pause();
      debugPrint('Player paused');
    } catch (e) {
      debugPrint('Error pausing player: $e');
    }

    // Save final watched duration before disposing
    if (_historyTracked) {
      final currentPosition = player.state.position;
      final historyProvider = context.read<WatchHistoryProvider>();
      historyProvider.updateWatchedDuration(widget.url, currentPosition);
      debugPrint('Final watched duration saved: ${currentPosition.inSeconds}s');
    }

    // Properly dispose player and release resources
    try {
      player.dispose();
      debugPrint('Player disposed');
    } catch (e) {
      debugPrint('Error disposing player: $e');
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) {
          // Pause and stop player when navigating back
          try {
            player.pause();
          } catch (e) {
            debugPrint('Error pausing on pop: $e');
          }
        }
      },
      child: Scaffold(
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
                onTap: () {
                  // Pause player before navigating back
                  try {
                    player.pause();
                  } catch (e) {
                    debugPrint('Error pausing on close: $e');
                  }
                  Navigator.of(context).pop();
                },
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
      ),
    );
  }
}
