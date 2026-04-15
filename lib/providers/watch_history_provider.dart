import 'package:flutter/material.dart';
import '../utils/url_utils.dart';

/// Model for watched video history
class WatchHistoryItem {
  final String id;
  String title; // Mutable to allow title updates with better parsing
  final String url;
  final DateTime watchedAt;
  int viewCount; // How many times watched
  Duration totalDuration; // Total duration of the video
  Duration watchedDuration; // How much of the video was watched

  WatchHistoryItem({
    required this.id,
    required this.title,
    required this.url,
    required this.watchedAt,
    this.viewCount = 1,
    this.totalDuration = Duration.zero,
    this.watchedDuration = Duration.zero,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'watchedAt': watchedAt.toIso8601String(),
      'viewCount': viewCount,
      'totalDuration': totalDuration.inMilliseconds,
      'watchedDuration': watchedDuration.inMilliseconds,
    };
  }

  factory WatchHistoryItem.fromJson(Map<String, dynamic> json) {
    return WatchHistoryItem(
      id: json['id'],
      title: json['title'],
      url: json['url'],
      watchedAt: DateTime.parse(json['watchedAt']),
      viewCount: json['viewCount'] ?? 1,
      totalDuration: Duration(milliseconds: json['totalDuration'] ?? 0),
      watchedDuration: Duration(milliseconds: json['watchedDuration'] ?? 0),
    );
  }
}

/// Provider for managing watch history
class WatchHistoryProvider extends ChangeNotifier {
  final List<WatchHistoryItem> _history = [];

  List<WatchHistoryItem> get history => _history.reversed.toList(); // Newest first
  List<WatchHistoryItem> get recentHistory => history.take(10).toList(); // Last 10

  /// Add or update watch history
  void addToHistory({
    required String title,
    required String url,
    Duration totalDuration = Duration.zero,
    Duration watchedDuration = Duration.zero,
  }) {
    // Always parse the title from URL to avoid domain names
    final parsedTitle = _parseTitle(title, url);
    final id = url.hashCode.toString();
    
    // Check if already in history
    final existingIndex = _history.indexWhere((item) => item.id == id);
    
    if (existingIndex >= 0) {
      // Update existing entry with parsed title and duration
      _history[existingIndex].viewCount += 1;
      _history[existingIndex].title = parsedTitle; // Update to clean title
      _history[existingIndex].totalDuration = totalDuration;
      _history[existingIndex].watchedDuration = watchedDuration;
      // Move to top (remove and re-add)
      final item = _history.removeAt(existingIndex);
      _history.add(item);
    } else {
      // Add new entry
      _history.add(
        WatchHistoryItem(
          id: id,
          title: parsedTitle,
          url: url,
          watchedAt: DateTime.now(),
          totalDuration: totalDuration,
          watchedDuration: watchedDuration,
        ),
      );
    }
    
    notifyListeners();
    debugPrint('Added to history: $parsedTitle');
  }
  
  /// Parse title from URL or existing title string
  /// Uses UrlUtils for consistent domain removal and title parsing
  static String _parseTitle(String title, String url) {
    // Always use UrlUtils.parseTitleFromUrl for consistent parsing across the app
    // This handles domain removal, file extension removal, and proper formatting
    return UrlUtils.parseTitleFromUrl(title.isNotEmpty ? title : url);
  }
  
  /// Extract filename from URL (kept for compatibility but delegates to UrlUtils)
  static String _parseFromUrl(String url) {
    return UrlUtils.parseTitleFromUrl(url);
  }

  /// Remove specific history item
  void removeFromHistory(WatchHistoryItem item) {
    _history.removeWhere((h) => h.id == item.id);
    notifyListeners();
    debugPrint('Removed from history: ${item.title}');
  }

  /// Clear all history
  void clearHistory() {
    _history.clear();
    notifyListeners();
    debugPrint('Cleared watch history');
  }

  /// Get most watched videos
  List<WatchHistoryItem> getMostWatched() {
    final sorted = [..._history];
    sorted.sort((a, b) => b.viewCount.compareTo(a.viewCount));
    return sorted.take(5).toList();
  }

  /// Update the duration of the last added history item
  /// This is used when duration becomes available after initial tracking
  void updateLastItemDuration(Duration duration) {
    if (_history.isNotEmpty) {
      _history.last.totalDuration = duration;
      notifyListeners();
      debugPrint('Updated last history item duration to ${duration.inSeconds}s');
    }
  }

  /// Update the watched duration for a specific video URL
  /// This is called continuously while the video is playing
  void updateWatchedDuration(String url, Duration duration) {
    final id = url.hashCode.toString();
    final index = _history.indexWhere((item) => item.id == id);
    
    if (index >= 0) {
      final shouldNotify = _history[index].watchedDuration != duration;
      _history[index].watchedDuration = duration;
      
      // Only notify if duration actually changed to avoid excessive redraws
      if (shouldNotify) {
        notifyListeners();
      }
    }
  }
}
