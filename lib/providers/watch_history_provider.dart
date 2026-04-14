import 'package:flutter/material.dart';

/// Model for watched video history
class WatchHistoryItem {
  final String id;
  final String title;
  final String url;
  final DateTime watchedAt;
  int viewCount; // How many times watched

  WatchHistoryItem({
    required this.id,
    required this.title,
    required this.url,
    required this.watchedAt,
    this.viewCount = 1,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'url': url,
      'watchedAt': watchedAt.toIso8601String(),
      'viewCount': viewCount,
    };
  }

  factory WatchHistoryItem.fromJson(Map<String, dynamic> json) {
    return WatchHistoryItem(
      id: json['id'],
      title: json['title'],
      url: json['url'],
      watchedAt: DateTime.parse(json['watchedAt']),
      viewCount: json['viewCount'] ?? 1,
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
  }) {
    final id = url.hashCode.toString();
    
    // Check if already in history
    final existingIndex = _history.indexWhere((item) => item.id == id);
    
    if (existingIndex >= 0) {
      // Update existing entry
      _history[existingIndex].viewCount += 1;
      // Move to top (remove and re-add)
      final item = _history.removeAt(existingIndex);
      _history.add(item);
    } else {
      // Add new entry
      _history.add(
        WatchHistoryItem(
          id: id,
          title: title,
          url: url,
          watchedAt: DateTime.now(),
        ),
      );
    }
    
    notifyListeners();
    debugPrint('Added to history: $title');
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
}
