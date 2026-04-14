import 'package:flutter/material.dart';
import 'package:app_links/app_links.dart';

/// Model to represent a deep link action
class DeepLinkAction {
  final String action; // 'play' or 'download'
  final String url;
  final String? name; // For downloads

  DeepLinkAction({
    required this.action,
    required this.url,
    this.name,
  });
}

/// Provider that listens for deep links and handles app navigation
class DeepLinkProvider extends ChangeNotifier {
  final AppLinks _appLinks = AppLinks();
  DeepLinkAction? _lastDeepLinkAction;
  
  DeepLinkProvider() {
    _setupDeepLinkListener();
  }

  DeepLinkAction? get lastDeepLinkAction => _lastDeepLinkAction;

  /// Setup listener for incoming deep links
  void _setupDeepLinkListener() {
    // Listen for incoming deep links (app already running)
    _appLinks.uriLinkStream.listen(
      (Uri uri) {
        _handleDeepLink(uri);
      },
      onError: (err) {
        debugPrint('Deep link error: $err');
      },
    );
  }

  /// Parse and handle the deep link
  /// Supported formats:
  /// - myplayer://play?url=https://your-server.com/video.mp4
  /// - myplayer://download?url=https://your-server.com/video.mp4&name=video-title
  void _handleDeepLink(Uri uri) {
    debugPrint('Deep link received: ${uri.toString()}');
    
    if (uri.scheme == 'myplayer') {
      final action = uri.host; // 'play' or 'download'
      final videoUrl = uri.queryParameters['url'];
      final videoName = uri.queryParameters['name'];
      
      if (videoUrl != null && videoUrl.isNotEmpty) {
        _lastDeepLinkAction = DeepLinkAction(
          action: action,
          url: videoUrl,
          name: videoName,
        );
        notifyListeners();
        debugPrint('Deep link action: $action, URL: $videoUrl, Name: $videoName');
      } else {
        debugPrint('No URL parameter found in deep link');
      }
    } else {
      debugPrint('Invalid deep link scheme: ${uri.scheme}');
    }
  }

  /// Get the initial deep link when app is launched
  Future<Uri?> getInitialLink() async {
    try {
      final initialLink = await _appLinks.getInitialLink();
      if (initialLink != null) {
        _handleDeepLink(initialLink);
      }
      return initialLink;
    } catch (e) {
      debugPrint('Error getting initial link: $e');
      return null;
    }
  }

  /// Clear the last deep link action
  void clearLastDeepLinkAction() {
    _lastDeepLinkAction = null;
    notifyListeners();
  }

  @override
  void dispose() {
    super.dispose();
  }
}
