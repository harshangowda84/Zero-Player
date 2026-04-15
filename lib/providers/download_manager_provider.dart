import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';

/// Model for a downloaded video file
class DownloadedVideo {
  final String id;
  final String name;
  final String filePath;
  final int fileSize;
  final DateTime downloadedAt;

  DownloadedVideo({
    required this.id,
    required this.name,
    required this.filePath,
    required this.fileSize,
    required this.downloadedAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'filePath': filePath,
      'fileSize': fileSize,
      'downloadedAt': downloadedAt.toIso8601String(),
    };
  }

  factory DownloadedVideo.fromJson(Map<String, dynamic> json) {
    return DownloadedVideo(
      id: json['id'],
      name: json['name'],
      filePath: json['filePath'],
      fileSize: json['fileSize'],
      downloadedAt: DateTime.parse(json['downloadedAt']),
    );
  }
}

/// Model for an active (in-progress) download
class ActiveDownload {
  final String id;
  final String name;
  final String url;
  final String filePath;
  double progress; // 0-100
  bool isPaused;
  int bytesReceived;
  int totalBytes;

  ActiveDownload({
    required this.id,
    required this.name,
    required this.url,
    required this.filePath,
    this.progress = 0,
    this.isPaused = false,
    this.bytesReceived = 0,
    this.totalBytes = 0,
  });

  String get progressText => '${progress.toStringAsFixed(1)}%';
  String get speedText {
    // Simple speed calculation
    return '${(totalBytes ~/ 1024 ~/ 1024)} MB';
  }
}

/// Provider for managing video downloads
class DownloadManagerProvider extends ChangeNotifier {
  final Dio _dio = Dio();
  final List<DownloadedVideo> _downloadedVideos = [];
  final List<ActiveDownload> _activeDownloads = [];
  
  Map<String, CancelToken> _cancelTokens = {};
  Map<String, bool> _pausedDownloads = {}; // id -> isPaused
  Map<String, String> _cancellationReason = {}; // id -> reason (user_cancelled, network_error, etc.)

  List<DownloadedVideo> get downloadedVideos => _downloadedVideos;
  List<ActiveDownload> get activeDownloads => _activeDownloads;
  
  double getDownloadProgress(String id) {
    final active = _activeDownloads.firstWhere(
      (d) => d.id == id,
      orElse: () => ActiveDownload(id: '', name: '', url: '', filePath: ''),
    );
    return active.progress;
  }

  bool isDownloading(String id) => _cancelTokens.containsKey(id);
  bool isDownloadPaused(String id) => _pausedDownloads[id] ?? false;
  String getCancellationReason(String id) => _cancellationReason[id] ?? 'unknown';

  DownloadManagerProvider() {
    _loadDownloadedVideos();
  }

  /// Load list of previously downloaded videos
  Future<void> _loadDownloadedVideos() async {
    try {
      // Always scan the videos directory, regardless of library.json
      // This ensures downloads persist even after app reinstall during development
      await _scanDownloadedVideos();
    } catch (e) {
      debugPrint('Error loading downloaded videos: $e');
    }
  }

  /// Scan documents directory for video files
  Future<void> _scanDownloadedVideos() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final videosDir = Directory('${dir.path}/videos');
      
      debugPrint('📂 Scanning for videos in: ${videosDir.path}');
      
      if (videosDir.existsSync()) {
        final files = videosDir.listSync();
        debugPrint('📂 Found ${files.length} files in videos directory');
        
        for (var file in files) {
          if (file is File && !file.path.endsWith('.download')) {
            final stat = file.statSync();
            _downloadedVideos.add(
              DownloadedVideo(
                id: file.path.hashCode.toString(),
                name: file.path.split('/').last,
                filePath: file.path,
                fileSize: stat.size,
                downloadedAt: stat.modified,
              ),
            );
            debugPrint('✅ Loaded video: ${file.path.split('/').last}');
          }
        }
        notifyListeners();
        debugPrint('📂 Total downloaded videos: ${_downloadedVideos.length}');
      } else {
        debugPrint('📂 Videos directory does not exist yet');
      }
    } catch (e) {
      debugPrint('Error scanning downloaded videos: $e');
    }
  }

  /// Start downloading a video
  /// Returns the local file path on success
  Future<String?> downloadVideo({
    required String url,
    required String fileName,
    required Function(double progress) onProgress,
  }) async {
    final id = url.hashCode.toString();
    
    try {
      debugPrint('🔵 Starting download for: $url');
      debugPrint('📥 File will be saved as: $fileName');
      
      final dir = await getApplicationDocumentsDirectory();
      final videosDir = Directory('${dir.path}/videos');
      
      debugPrint('📂 App documents directory: ${dir.path}');
      debugPrint('📂 Videos directory: ${videosDir.path}');
      
      if (!videosDir.existsSync()) {
        videosDir.createSync(recursive: true);
        debugPrint('📂 Created videos directory: ${videosDir.path}');
      }

      final filePath = '${videosDir.path}/$fileName';
      debugPrint('💾 Full file path: $filePath');
      
      final cancelToken = CancelToken();
      _cancelTokens[id] = cancelToken;
      _pausedDownloads[id] = false;

      // Add to active downloads
      final activeDownload = ActiveDownload(
        id: id,
        name: fileName,
        url: url,
        filePath: filePath,
      );
      _activeDownloads.add(activeDownload);
      notifyListeners();

      debugPrint('📥 Dio download starting...');
      await _dio.download(
        url,
        filePath,
        cancelToken: cancelToken,
        onReceiveProgress: (received, total) {
          debugPrint('📥 Progress: $received / $total bytes');
          if (total != -1) {
            final progress = (received / total) * 100;
            activeDownload.progress = progress;
            activeDownload.bytesReceived = received;
            activeDownload.totalBytes = total;
            onProgress(progress);
            notifyListeners();
          }
        },
      );
      debugPrint('📥 Dio download finished');

      // Verify file exists before adding to library
      final file = File(filePath);
      if (!file.existsSync()) {
        debugPrint('❌ ERROR: Downloaded file does not exist at: $filePath');
        return null;
      }

      // Add to completed library
      final video = DownloadedVideo(
        id: id,
        name: fileName,
        filePath: filePath,
        fileSize: file.lengthSync(),
        downloadedAt: DateTime.now(),
      );

      debugPrint('✅ Download file size: ${video.fileSize} bytes');
      debugPrint('✅ File verified at: $filePath');
      _downloadedVideos.add(video);
      _activeDownloads.removeWhere((d) => d.id == id);
      _cancelTokens.remove(id);
      _pausedDownloads.remove(id);
      
      notifyListeners();
      debugPrint('✅ Download completed: $filePath (${video.fileSize} bytes)');
      
      return filePath;
    } on DioException catch (e) {
      // Handle cancellation and other dio errors
      if (e.type == DioExceptionType.cancel) {
        debugPrint('❌ Download cancelled by user: $id');
        _cancellationReason[id] = 'user_cancelled';
      } else {
        debugPrint('❌ Dio Error - Type: ${e.type}, Message: ${e.message}');
        debugPrint('❌ Response: ${e.response?.statusCode} - ${e.response?.statusMessage}');
        _cancellationReason[id] = 'network_error';
      }
      
      // Clean up
      _activeDownloads.removeWhere((d) => d.id == id);
      _cancelTokens.remove(id);
      _pausedDownloads.remove(id);
      
      // Delete partial file
      try {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = '${dir.path}/videos/$fileName';
        final file = File(filePath);
        if (file.existsSync()) {
          file.deleteSync();
          debugPrint('Deleted partial file: $filePath');
        }
      } catch (deleteError) {
        debugPrint('Error deleting partial file: $deleteError');
      }
      
      notifyListeners();
      return null;
    } catch (e) {
      debugPrint('❌ Unexpected error: ${e.runtimeType} - $e');
      _cancellationReason[id] = 'other_error';
      _activeDownloads.removeWhere((d) => d.id == id);
      _cancelTokens.remove(id);
      _pausedDownloads.remove(id);
      notifyListeners();
      return null;
    }
  }

  /// Pause an active download
  Future<void> pauseDownload(String id) async {
    final cancelToken = _cancelTokens[id];
    if (cancelToken != null) {
      _pausedDownloads[id] = true;
      // Note: Dio doesn't have built-in pause, so we cancel and user must resume
      // In a production app, implement proper pause with byte ranges
      notifyListeners();
      debugPrint('Download paused: $id');
    }
  }

  /// Resume a paused download
  Future<void> resumeDownload(String id) async {
    final active = _activeDownloads.firstWhere(
      (d) => d.id == id,
      orElse: () => ActiveDownload(id: '', name: '', url: '', filePath: ''),
    );
    
    if (active.id.isNotEmpty) {
      _pausedDownloads[id] = false;
      // In production, use byte range requests to resume from where it paused
      notifyListeners();
      debugPrint('Download resumed: $id');
    }
  }

  /// Cancel an ongoing download
  Future<void> cancelDownload(String id) async {
    try {
      // First, find the active download before removing it
      final activeIndex = _activeDownloads.indexWhere((d) => d.id == id);
      if (activeIndex == -1) {
        debugPrint('Download not found: $id');
        return;
      }
      
      final active = _activeDownloads[activeIndex];
      
      // Mark as user-cancelled before removing
      _cancellationReason[id] = 'user_cancelled';
      
      // Cancel the download token - this will throw DioException
      final cancelToken = _cancelTokens[id];
      if (cancelToken != null) {
        cancelToken.cancel('Download cancelled by user');
      }
      
      // Remove from tracking
      _cancelTokens.remove(id);
      _activeDownloads.removeWhere((d) => d.id == id);
      _pausedDownloads.remove(id);
      
      // Clean up partial file
      try {
        final file = File(active.filePath);
        if (file.existsSync()) {
          file.deleteSync();
          debugPrint('Deleted partial download file: ${active.filePath}');
        }
      } catch (e) {
        debugPrint('Error deleting partial download: $e');
      }
      
      notifyListeners();
      debugPrint('Download cancelled successfully: $id');
    } catch (e) {
      debugPrint('Error during cancelDownload: $e');
      // Ensure cleanup even if there's an error
      _cancelTokens.remove(id);
      _activeDownloads.removeWhere((d) => d.id == id);
      _pausedDownloads.remove(id);
      notifyListeners();
    }
  }

  /// Delete a downloaded video
  Future<void> deleteVideo(DownloadedVideo video) async {
    try {
      final file = File(video.filePath);
      if (file.existsSync()) {
        file.deleteSync();
      }
      _downloadedVideos.remove(video);
      notifyListeners();
      debugPrint('Video deleted: ${video.filePath}');
    } catch (e) {
      debugPrint('Error deleting video: $e');
    }
  }

  @override
  void dispose() {
    for (var token in _cancelTokens.values) {
      token.cancel('Provider disposed');
    }
    _cancelTokens.clear();
    super.dispose();
  }
}
