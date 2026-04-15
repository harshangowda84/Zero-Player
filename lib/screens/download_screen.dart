import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/download_manager_provider.dart';
import '../utils/app_alerts.dart';
import 'player_screen.dart';

/// Download Screen for downloading and managing video downloads
class DownloadScreen extends StatefulWidget {
  final String? initialUrl;
  final String? initialName;

  const DownloadScreen({
    Key? key,
    this.initialUrl,
    this.initialName,
  }) : super(key: key);

  @override
  State<DownloadScreen> createState() => _DownloadScreenState();
}

class _DownloadScreenState extends State<DownloadScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  String _extractedFileName = '';
  bool _isDownloading = false;
  late TabController _tabController;

  /// Extract filename from URL without domain and extension
  /// Example: https://example.com/videos/my-video.mp4 → my-video
  /// Only extracts the actual filename, removes domain parts
  String _extractFileNameFromUrl(String url) {
    try {
      url = url.trim();
      if (url.isEmpty) return '';
      
      // Remove query parameters and fragments first
      if (url.contains('?')) {
        url = url.substring(0, url.indexOf('?'));
      }
      if (url.contains('#')) {
        url = url.substring(0, url.indexOf('#'));
      }
      
      // Parse the URI
      Uri uri;
      try {
        uri = Uri.parse(url);
      } catch (e) {
        debugPrint('Failed to parse URL: $e');
        return '';
      }
      
      String path = uri.path;
      
      // If no path, return empty
      if (path.isEmpty || path == '/') {
        debugPrint('No path found in URL');
        return '';
      }
      
      // Split path by forward slash and filter empty segments
      final segments = path.split('/').where((s) => s.isNotEmpty).toList();
      if (segments.isEmpty) return '';
      
      // Get the LAST segment only (this is the actual filename)
      String fileName = segments.last;
      
      // Remove URL encoding (%20 = space, %2D = dash, etc.)
      fileName = Uri.decodeComponent(fileName);
      
      // Remove file extensions (.mp4, .mkv, .mov, .flv, .avi, etc.)
      final extensionIndex = fileName.lastIndexOf('.');
      if (extensionIndex > 0 && extensionIndex < fileName.length - 1) {
        fileName = fileName.substring(0, extensionIndex);
      }
      
      // Remove domain-like patterns (www., domain names with dots)
      // Remove anything that looks like a domain (contains dots and lowercase)
      fileName = fileName.replaceAll(RegExp(r'www\d*\.'), '');
      
      // Remove patterns like "site.com_" or similar domain artifacts
      fileName = fileName.replaceAll(RegExp(r'^[a-zA-Z0-9.-]+[_-]'), '');
      
      // Replace spaces, underscores, and dots with hyphens for consistency
      fileName = fileName.replaceAll(RegExp(r'[\s_\.]+'), '-');
      
      // Remove invalid filename characters, keep only alphanumeric and hyphens
      fileName = fileName.replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '');
      
      // Clean up multiple consecutive hyphens
      fileName = fileName.replaceAll(RegExp(r'-{2,}'), '-');
      
      // Trim hyphens from start and end
      fileName = fileName.replaceAll(RegExp(r'^-+|-+$'), '');
      
      return fileName.isNotEmpty ? fileName : '';
    } catch (e) {
      debugPrint('❌ Error extracting filename: $e');
      return '';
    }
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    // Listen to URL changes and auto-extract filename
    _urlController.addListener(() {
      final extractedName = _extractFileNameFromUrl(_urlController.text);
      setState(() {
        _extractedFileName = extractedName;
      });
      debugPrint('📝 Extracted filename: $_extractedFileName');
    });
    
    // Pre-populate fields if initial values provided
    if (widget.initialUrl != null) {
      _urlController.text = widget.initialUrl!;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  /// Open dialog to edit the extracted filename
  void _editFileName() {
    final editingController = TextEditingController(text: _extractedFileName);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Filename'),
        content: TextField(
          controller: editingController,
          decoration: InputDecoration(
            labelText: 'Filename (without .mp4)',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            hintText: 'Enter filename',
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _extractedFileName = editingController.text.trim()
                    .replaceAll(RegExp(r'[^a-zA-Z0-9-]'), '')
                    .replaceAll(RegExp(r'-{2,}'), '-')
                    .replaceAll(RegExp(r'^-+|-+$'), '');
              });
              editingController.dispose();
              Navigator.pop(context);
              debugPrint('📝 Filename edited to: $_extractedFileName');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  /// Show a beautiful download started dialog
  void _showDownloadStartedDialog(String fileName) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Green checkmark circle - lighter background
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: const Color(0xFFE8F8F5),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 50,
                color: Color(0xFF1ABC9C),
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            const Text(
              'Download Started',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
                letterSpacing: 0.3,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            
            // Show just the filename
            Text(
              fileName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 24),
            
            // OK Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1ABC9C),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  'OK',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Show cancel confirmation dialog
  void _showCancelConfirmationDialog(
    BuildContext context,
    ActiveDownload download,
    DownloadManagerProvider downloadManager,
  ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        backgroundColor: Colors.white,
        contentPadding: const EdgeInsets.all(32),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            const Text(
              'Cancel Download?',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A1A1A),
                letterSpacing: 0.3,
              ),
            ),
            const SizedBox(height: 20),
            
            // Confirmation message with filename
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
                children: [
                  const TextSpan(
                    text: 'Are you sure you want to cancel the download of "',
                  ),
                  TextSpan(
                    text: download.name,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                  ),
                  const TextSpan(
                    text: '"?',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Warning text
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Colors.red.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.red[600],
                    size: 18,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'The partially downloaded file will be deleted.',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.red[700],
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            
            // Buttons
            Row(
              children: [
                // No Button
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'No',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF6B5FFF),
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                
                // Yes, Cancel Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      downloadManager.cancelDownload(download.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Yes, Cancel',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _startDownload(DownloadManagerProvider downloadManager) {
    // Prevent multiple downloads
    if (_isDownloading) {
      AppAlerts.showWarning(
        context,
        message: 'A download is already in progress',
      );
      return;
    }

    final url = _urlController.text.trim();
    final name = _extractedFileName.trim();

    debugPrint('🔵 Download request - URL: $url, Name: $name');

    if (url.isEmpty) {
      AppAlerts.showError(
        context,
        message: 'Please enter a valid video URL',
      );
      return;
    }

    if (name.isEmpty) {
      AppAlerts.showError(
        context,
        message: 'Could not extract filename from URL. Please ensure URL has a valid filename.',
      );
      return;
    }

    final fileName = name.endsWith('.mp4') ? name : '$name.mp4';

    // Set downloading state and switch to Active tab immediately
    setState(() {
      _isDownloading = true;
    });
    _tabController.animateTo(1);

    // Clear input fields immediately
    _urlController.clear();

    // Show Download Started dialog
    _showDownloadStartedDialog(fileName);

    downloadManager.downloadVideo(
      url: url,
      fileName: fileName,
      onProgress: (progress) {
        debugPrint('📊 Download progress: ${progress.toStringAsFixed(2)}%');
      },
    ).then((filePath) {
      if (!mounted) return;

      if (filePath != null) {
        AppAlerts.showSuccess(
          context,
          message: '✓ Download completed successfully!',
        );
      } else {
        // Check the reason for download failure
        final downloadId = url.hashCode.toString();
        final reason = downloadManager.getCancellationReason(downloadId);
        String message = 'Download failed';
        
        if (reason == 'user_cancelled') {
          message = 'Download cancelled by user';
        } else if (reason == 'network_error') {
          message = 'Download failed due to network error. Please check your connection.';
        } else if (reason == 'other_error') {
          message = 'Download failed. Please try again.';
        }
        
        AppAlerts.showWarning(
          context,
          message: message,
        );
      }

      // Reset downloading state
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Downloads'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1A1A1A),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Column(
            children: [
              TabBar(
                controller: _tabController,
                isScrollable: false,
                physics: const NeverScrollableScrollPhysics(),
                labelColor: const Color(0xFF6B5FFF),
                unselectedLabelColor: Colors.grey[600],
                labelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.1,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                ),
                indicator: UnderlineTabIndicator(
                  borderSide: const BorderSide(
                    color: Color(0xFF6B5FFF),
                    width: 3,
                  ),
                  insets: EdgeInsets.symmetric(horizontal: 20),
                ),
                dividerColor: Colors.grey[200],
                dividerHeight: 1,
                tabs: const [
                  Tab(
                    text: 'New Download',
                    icon: Icon(Icons.cloud_upload_rounded),
                    iconMargin: EdgeInsets.only(bottom: 6),
                  ),
                  Tab(
                    text: 'Active',
                    icon: Icon(Icons.downloading_rounded),
                    iconMargin: EdgeInsets.only(bottom: 6),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      body: Consumer<DownloadManagerProvider>(
        builder: (context, downloadManager, _) {
          return TabBarView(
            controller: _tabController,
            physics: const BouncingScrollPhysics(),
            children: [
              // Tab 1: New Download with animation
              _buildNewDownloadTab(downloadManager),
              
              // Tab 2: Active Downloads with animation
              _buildActiveDownloadsTab(downloadManager),
            ],
          );
        },
      ),
    );
  }

  Widget _buildNewDownloadTab(DownloadManagerProvider downloadManager) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Modern header with icon
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B5FFF), Color(0xFF9B8FFF)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF6B5FFF).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.download_outlined,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Download New Video',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1A1A1A),
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Enter video details below',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                        letterSpacing: 0.1,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          
          // URL Input with modern styling
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              hintText: 'Paste video URL here',
              labelText: 'Video URL',
              labelStyle: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6B5FFF),
                letterSpacing: 0.1,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.0),
                borderSide: BorderSide(
                  color: Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.0),
                borderSide: BorderSide(
                  color: Colors.grey[300]!,
                  width: 1.5,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14.0),
                borderSide: const BorderSide(
                  color: Color(0xFF6B5FFF),
                  width: 2,
                ),
              ),
              filled: true,
              fillColor: Colors.grey[50],
              prefixIcon: const Icon(
                Icons.link_outlined,
                color: Color(0xFF6B5FFF),
                size: 22,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Display extracted filename
          if (_extractedFileName.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: const Color(0xFF6B5FFF).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF6B5FFF).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: Color(0xFF6B5FFF),
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Filename detected',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B5FFF),
                            letterSpacing: 0.1,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '$_extractedFileName.mp4',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF1A1A1A),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _editFileName(),
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: Color(0xFF6B5FFF),
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ],
              ),
            )
          else if (_urlController.text.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.orange.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_outlined,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Could not extract filename. Check URL format.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 28),

          // Download Button with modern ripple effect
          Container(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6B5FFF), Color(0xFF9B8FFF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6B5FFF).withOpacity(_isDownloading ? 0.25 : 0.35),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _isDownloading ? null : () => _startDownload(downloadManager),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_isDownloading)
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      else
                        const Icon(Icons.download_rounded, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _isDownloading ? 'Downloading...' : 'Start Download',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),

          // Tips Section
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tips',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                SizedBox(height: 8),
                Text('• Use direct links to video files'),
                SizedBox(height: 4),
                Text('• Downloads are saved locally'),
                SizedBox(height: 4),
                Text('• You can pause active downloads'),
                SizedBox(height: 4),
                Text('• Completed videos appear in Library'),
                SizedBox(height: 4),
                Text('• Keep your device connected'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveDownloadsTab(DownloadManagerProvider downloadManager) {
    final activeDownloads = downloadManager.activeDownloads;

    if (activeDownloads.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.cloud_download, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No active downloads',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _tabController.animateTo(0);
              },
              child: const Text('Start a Download'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12.0),
      itemCount: activeDownloads.length,
      itemBuilder: (context, index) {
        final download = activeDownloads[index];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  download.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),

                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: LinearProgressIndicator(
                    value: download.progress / 100,
                    minHeight: 10.0,
                    backgroundColor: Colors.grey[300],
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Colors.green,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Progress Text and Size
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${download.progress.toStringAsFixed(1)}%',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      '${(download.bytesReceived ~/ 1024 ~/ 1024)} MB / ${(download.totalBytes ~/ 1024 ~/ 1024)} MB',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Cancel Button Only
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      _showCancelConfirmationDialog(context, download, downloadManager);
                    },
                    icon: const Icon(Icons.cancel),
                    label: const Text('Cancel'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLibraryTab(DownloadManagerProvider downloadManager) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF6B5FFF).withOpacity(0.1),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: Color(0xFF6B5FFF),
              size: 50,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Library Moved',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1A1A1A),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Your downloaded videos are managed in the Home screen under the Library tab.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
              height: 1.6,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.arrow_back_rounded),
            label: const Text('Go to Home'),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6B5FFF),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
          ),
        ],
      ),
    );
  }
}
