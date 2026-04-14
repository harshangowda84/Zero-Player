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
  final TextEditingController _nameController = TextEditingController();
  bool _isDownloading = false;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Pre-populate fields if initial values provided
    if (widget.initialUrl != null) {
      _urlController.text = widget.initialUrl!;
    }
    if (widget.initialName != null) {
      _nameController.text = widget.initialName!;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    _nameController.dispose();
    _tabController.dispose();
    super.dispose();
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
    final name = _nameController.text.trim();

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
        message: 'Please enter a file name for the video',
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
    _nameController.clear();

    AppAlerts.showInfo(
      context,
      message: 'Starting download: $fileName',
    );

    downloadManager.downloadVideo(
      url: url,
      fileName: fileName,
      onProgress: (progress) {
        debugPrint('Download progress: ${progress.toStringAsFixed(2)}%');
      },
    ).then((filePath) {
      if (!mounted) return;

      if (filePath != null) {
        AppAlerts.showSuccess(
          context,
          message: '✓ Download completed successfully!',
        );
      } else {
        AppAlerts.showError(
          context,
          message: 'Download failed or was cancelled',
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
                  Tab(
                    text: 'Library',
                    icon: Icon(Icons.video_library_outlined),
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
            physics: const NeverScrollableScrollPhysics(),
            children: [
              // Tab 1: New Download with animation
              _buildNewDownloadTab(downloadManager),
              
              // Tab 2: Active Downloads with animation
              _buildActiveDownloadsTab(downloadManager),
              
              // Tab 3: Completed Downloads (Library) with animation
              _buildLibraryTab(downloadManager),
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

          // File Name Input
          TextField(
            controller: _nameController,
            decoration: InputDecoration(
              hintText: 'my-video',
              labelText: 'File Name (without extension)',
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
                Icons.description_outlined,
                color: Color(0xFF6B5FFF),
                size: 22,
              ),
              suffixText: '.mp4',
              suffixStyle: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 16,
              ),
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
        final isPaused = downloadManager.isDownloadPaused(download.id);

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
                      '${download.speedText} / ${(download.totalBytes ~/ 1024 ~/ 1024)} MB',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    // Pause/Resume Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (isPaused) {
                            downloadManager.resumeDownload(download.id);
                          } else {
                            downloadManager.pauseDownload(download.id);
                          }
                        },
                        icon: Icon(
                          isPaused ? Icons.play_arrow : Icons.pause,
                        ),
                        label: Text(isPaused ? 'Resume' : 'Pause'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isPaused ? Colors.blue : Colors.orange,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),

                    // Cancel Button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          downloadManager.cancelDownload(download.id);
                          AppAlerts.showWarning(
                            context,
                            message: 'Download cancelled',
                          );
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildLibraryTab(DownloadManagerProvider downloadManager) {
    final videos = downloadManager.downloadedVideos;

    if (videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_library, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            const Text(
              'No downloaded videos yet',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _tabController.animateTo(0);
              },
              child: const Text('Download a Video'),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12.0),
      itemCount: videos.length,
      itemBuilder: (context, index) {
        final video = videos[index];

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 8.0),
          elevation: 3,
          child: ListTile(
            leading: const Icon(Icons.video_file, color: Colors.blue),
            title: Text(
              video.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${(video.fileSize / 1024 / 1024).toStringAsFixed(2)} MB • ${video.downloadedAt.toString().split('.')[0]}',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            trailing: PopupMenuButton(
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: const Text('Play'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => PlayerScreen(
                          url: video.filePath,
                          isLocalFile: true,
                          videoTitle: video.name,
                        ),
                      ),
                    );
                  },
                ),
                PopupMenuItem(
                  child: const Text('Delete'),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Video?'),
                        content: Text('Delete "${video.name}"?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              downloadManager.deleteVideo(video);
                              Navigator.pop(context);
                              AppAlerts.showSuccess(
                                context,
                                message: 'Video deleted successfully',
                              );
                            },
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PlayerScreen(
                    url: video.filePath,
                    isLocalFile: true,
                    videoTitle: video.name,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
