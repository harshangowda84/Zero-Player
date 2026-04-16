import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/deep_link_provider.dart';
import '../providers/download_manager_provider.dart';
import '../providers/watch_history_provider.dart';
import '../utils/app_alerts.dart';
import '../utils/url_utils.dart';
import 'player_screen.dart';
import 'download_screen.dart';

/// Redesigned Home Screen with clean modern light theme
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TextEditingController _urlController = TextEditingController();
  late TabController _tabController;
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    // Optimized for high refresh rates with smooth timings
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOutCubic),
    );
    _fadeController.forward();
    _setupDeepLinkListener();
  }

  void _setupDeepLinkListener() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final deepLinkProvider = context.read<DeepLinkProvider>();

      deepLinkProvider.getInitialLink().then((uri) {
        if (uri != null && deepLinkProvider.lastDeepLinkAction != null) {
          _handleDeepLinkAction(deepLinkProvider.lastDeepLinkAction!);
        }
      });

      deepLinkProvider.addListener(() {
        if (deepLinkProvider.lastDeepLinkAction != null) {
          _handleDeepLinkAction(deepLinkProvider.lastDeepLinkAction!);
          deepLinkProvider.clearLastDeepLinkAction();
        }
      });
    });
  }

  void _handleDeepLinkAction(DeepLinkAction action) {
    if (action.action == 'play') {
      final title = action.name ?? UrlUtils.parseTitleFromUrl(action.url);
      _playVideo(action.url, title);
    } else if (action.action == 'download') {
      _downloadVideo(action.url, action.name);
    }
  }

  void _playVideo(String url, [String? title]) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PlayerScreen(
          url: url,
          isLocalFile: false,
          videoTitle: title,
        ),
      ),
    );
  }

  void _downloadVideo(String url, String? name) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => DownloadScreen(
          initialUrl: url,
          initialName: name,
        ),
      ),
    );
  }

  void _playFromUrl() {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      AppAlerts.showError(
        context,
        message: 'Please enter a valid video URL',
      );
      return;
    }
    final title = UrlUtils.parseTitleFromUrl(url);
    _playVideo(url, title);
    _urlController.clear();
  }

  void _showDeleteConfirmationDialog(BuildContext context, WatchHistoryItem video) {
    AppAlerts.showCustomDialog(
      context,
      title: 'Remove from History?',
      message: 'Are you sure you want to remove "${video.title}" from your watch history?',
      negativeBtnText: 'Cancel',
      positiveBtnText: 'Delete',
      positiveButtonColor: Colors.red.shade400,
      onPositiveClick: () {
        context.read<WatchHistoryProvider>().removeFromHistory(video);
        AppAlerts.showSuccess(
          context,
          title: 'Removed',
          message: 'Video removed from history',
          duration: const Duration(milliseconds: 2000),
        );
      },
    );
  }

  /// Format duration in MM:SS or H:MM:SS format
  String _formatDuration(Duration duration) {
    if (duration == Duration.zero) {
      return '0:00';
    }
    
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    } else {
      return '$minutes:${seconds.toString().padLeft(2, '0')}';
    }
  }

  void _showPasteUrlDialog() {
    final TextEditingController dialogUrlController = TextEditingController();
    final FocusNode focusNode = FocusNode();
    
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          title: const Text('Paste Video URL'),
          content: SingleChildScrollView(
            child: TextField(
              controller: dialogUrlController,
              focusNode: focusNode,
              obscureText: false,
              keyboardType: TextInputType.text,
              autocorrect: false,
              enableSuggestions: false,
              enableInteractiveSelection: true,
              spellCheckConfiguration: const SpellCheckConfiguration.disabled(),
              decoration: InputDecoration(
                hintText: 'Enter or paste URL...',
                hintStyle: TextStyle(
                  color: Colors.grey[400],
                  fontWeight: FontWeight.w500,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: Colors.grey[300]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
                ),
                prefixIcon: Icon(Icons.link_rounded, color: Colors.grey[400]),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                focusNode.unfocus();
                Navigator.pop(dialogContext);
                dialogUrlController.dispose();
                focusNode.dispose();
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: Color(0xFF6366F1), fontWeight: FontWeight.w600),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6366F1),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: () {
                final url = dialogUrlController.text.trim();
                if (url.isEmpty) {
                  AppAlerts.showError(
                    context,
                    message: 'Please enter a valid video URL',
                  );
                  return;
                }
                focusNode.unfocus();
                Navigator.pop(dialogContext);
                final title = UrlUtils.parseTitleFromUrl(url);
                _playVideo(url, title);
                dialogUrlController.dispose();
                focusNode.dispose();
              },
              child: const Text(
                'Play',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
void dispose() {
    _urlController.dispose();
    _tabController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobileSmall = screenWidth < 360;
    
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFC),
      appBar: _buildAppBar(),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              physics: const BouncingScrollPhysics(),
              children: [
                _buildPlayTab(),
                _buildHistoryTab(),
                _buildLibraryTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final isTablet = screenWidth > 600;
    
    // Responsive sizes
    final toolbarHeight = isMobileSmall ? 60.0 : isTablet ? 80.0 : 70.0;
    final iconSize = isMobileSmall ? 40.0 : isTablet ? 56.0 : 48.0;
    final titleFontSize = isMobileSmall ? 24.0 : isTablet ? 36.0 : 32.0;
    final iconInnerSize = isMobileSmall ? 22.0 : isTablet ? 30.0 : 26.0;
    final spacing = isMobileSmall ? 12.0 : isTablet ? 24.0 : 20.0;
    
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 12,
      toolbarHeight: toolbarHeight,
      title: Row(
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withOpacity(0.25),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.play_circle_filled_rounded,
              color: Colors.white,
              size: iconInnerSize,
            ),
          ),
          SizedBox(width: spacing),
          Flexible(
            child: ShaderMask(
              shaderCallback: (bounds) => const LinearGradient(
                colors: [
                  Color(0xFF6366F1),
                  Color(0xFF8B5CF6),
                ],
              ).createShader(bounds),
              child: Text(
                'Zero Player',
                style: GoogleFonts.bagelFatOne(
                  fontSize: titleFontSize,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.8,
                  shadows: [
                    Shadow(
                      blurRadius: 12,
                      color: const Color(0xFF6366F1).withOpacity(0.35),
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      foregroundColor: const Color(0xFF1A1A1A),
      surfaceTintColor: Colors.transparent,
    );
  }

  Widget _buildTabBar() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final padding = isMobileSmall ? 8.0 : 16.0;
    final verticalPadding = isMobileSmall ? 8.0 : 12.0;
    final labelSize = isMobileSmall ? 12.0 : 14.0;
    final iconSize = isMobileSmall ? 18.0 : 20.0;
    
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: verticalPadding),
      child: TabBar(
        controller: _tabController,
        isScrollable: false,
        physics: const NeverScrollableScrollPhysics(),
        labelColor: const Color(0xFF6366F1),
        unselectedLabelColor: Colors.grey[400],
        indicatorColor: const Color(0xFF6366F1),
        indicatorWeight: 3,
        labelStyle: TextStyle(
          fontSize: labelSize,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: labelSize,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
        dividerColor: Colors.transparent,
        tabs: [
          Tab(
            text: 'Stream',
            icon: Icon(Icons.play_arrow_rounded, size: iconSize),
            iconMargin: const EdgeInsets.only(bottom: 4),
          ),
          Tab(
            text: 'History',
            icon: Icon(Icons.history_rounded, size: iconSize),
            iconMargin: const EdgeInsets.only(bottom: 4),
          ),
          Tab(
            text: 'Library',
            icon: Icon(Icons.library_books_rounded, size: iconSize),
            iconMargin: const EdgeInsets.only(bottom: 4),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayTab() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final padding = isMobileSmall ? 12.0 : 20.0;
    final spacing = isMobileSmall ? 12.0 : 20.0;
    
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Welcome Banner
            _buildWelcomeBanner(),
            SizedBox(height: spacing),

            // Quick Play Section
            _buildQuickPlaySection(),
            SizedBox(height: spacing),

            // Featured Actions
            _buildFeaturedActions(),
            SizedBox(height: spacing),

            // Recent Videos
            _buildRecentVideos(),
            SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final iconSize = isMobileSmall ? 36.0 : 40.0;
    final iconInnerSize = isMobileSmall ? 18.0 : 22.0;
    final padding = isMobileSmall ? 12.0 : 16.0;
    final greetingSize = isMobileSmall ? 14.0 : 16.0;
    final subtitleSize = isMobileSmall ? 11.0 : 12.0;
    
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good Morning'
        : hour < 17
            ? 'Good Afternoon'
            : 'Good Evening';

    return Container(
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF6366F1).withOpacity(0.1),
            const Color(0xFF8B5CF6).withOpacity(0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF6366F1).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: const Color(0xFF6366F1).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.waving_hand_rounded,
              color: const Color(0xFF6366F1),
              size: iconInnerSize,
            ),
          ),
          SizedBox(width: isMobileSmall ? 8 : 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    fontSize: greetingSize,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1A1A1A),
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Stream unlimited videos',
                  style: TextStyle(
                    fontSize: subtitleSize,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickPlaySection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final titleSize = isMobileSmall ? 14.0 : 16.0;
    final spacing = isMobileSmall ? 8.0 : 12.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Play from URL',
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: spacing),
        _buildActionCard(
          icon: Icons.link_rounded,
          title: 'Paste URL',
          subtitle: 'From network',
          color: const Color(0xFF6366F1),
          onTap: _showPasteUrlDialog,
        ),
      ],
    );
  }

  Widget _buildFeaturedActions() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final titleSize = isMobileSmall ? 14.0 : 16.0;
    final spacing = isMobileSmall ? 8.0 : 12.0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Download from URL',
          style: TextStyle(
            fontSize: titleSize,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1A1A1A),
            letterSpacing: -0.3,
          ),
        ),
        SizedBox(height: spacing),
        _buildActionCard(
          icon: Icons.download_rounded,
          title: 'Download',
          subtitle: 'Offline viewing',
          color: const Color(0xFF10B981),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const DownloadScreen()),
          ),
        ),
      ],
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final iconSize = isMobileSmall ? 44.0 : 52.0;
    final iconInnerSize = isMobileSmall ? 24.0 : 28.0;
    final horizontalPadding = isMobileSmall ? 12.0 : 18.0;
    final verticalPadding = isMobileSmall ? 12.0 : 16.0;
    final spacing = isMobileSmall ? 12.0 : 18.0;
    final titleSize = isMobileSmall ? 14.0 : 16.0;
    final subtitleSize = isMobileSmall ? 12.0 : 13.0;
    final arrowSize = isMobileSmall ? 18.0 : 20.0;
    
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: verticalPadding),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: iconSize,
              height: iconSize,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: color,
                size: iconInnerSize,
              ),
            ),
            SizedBox(width: spacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: titleSize,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1A1A1A),
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: subtitleSize,
                      color: Colors.grey[500],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_rounded,
              color: color,
              size: arrowSize,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentVideos() {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobileSmall = screenWidth < 360;
    final titleSize = isMobileSmall ? 14.0 : 16.0;
    final spacing = isMobileSmall ? 8.0 : 12.0;
    
    return Consumer<WatchHistoryProvider>(
      builder: (context, historyProvider, _) {
        final videos = historyProvider.history.take(5).toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Recently Watched',
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A1A1A),
                    letterSpacing: -0.3,
                  ),
                ),
                if (videos.isNotEmpty)
                  TextButton(
                    onPressed: () => _tabController.animateTo(1),
                    child: const Text('See All'),
                  ),
              ],
            ),
            SizedBox(height: spacing),
            if (videos.isEmpty)
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    'No watched videos yet',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: videos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              // Play video directly
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PlayerScreen(
                                    url: video.url,
                                    videoTitle: video.title,
                                  ),
                                ),
                              );
                            },
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFF6366F1).withOpacity(0.2),
                                        const Color(0xFF8B5CF6).withOpacity(0.2),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.play_circle_outline_rounded,
                                    color: Color(0xFF6366F1),
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        video.title,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: Color(0xFF1A1A1A),
                                          letterSpacing: -0.2,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        '${_formatDuration(video.watchedDuration)} / ${_formatDuration(video.totalDuration)}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey[500],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _showDeleteConfirmationDialog(context, video);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(left: 8.0),
                            child: Icon(
                              Icons.delete_rounded,
                              color: Colors.red.shade400,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildHistoryTab() {
    return Consumer<WatchHistoryProvider>(
      builder: (context, historyProvider, _) {
        final videos = historyProvider.history;

        return videos.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.history_rounded,
                        color: Color(0xFF6366F1),
                        size: 40,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No watch history',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[400],
                      ),
                    ),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: videos.length,
                itemBuilder: (context, index) {
                  final video = videos[index];
                  return GestureDetector(
                    onTap: () {
                      // Play video directly
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PlayerScreen(
                            url: video.url,
                            videoTitle: video.title,
                          ),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF6366F1).withOpacity(0.2),
                                  const Color(0xFF8B5CF6).withOpacity(0.2),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.play_circle_outline_rounded,
                              color: Color(0xFF6366F1),
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  video.title,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${_formatDuration(video.watchedDuration)} / ${_formatDuration(video.totalDuration)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[500],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showDeleteConfirmationDialog(context, video),
                            child: Icon(
                              Icons.delete_rounded,
                              color: Colors.red.shade400,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
      },
    );
  }

  Widget _buildLibraryTab() {
    return Consumer<DownloadManagerProvider>(
      builder: (context, downloadManager, _) {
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
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16.0),
          itemCount: videos.length,
          itemBuilder: (context, index) {
            final video = videos[index];
            final fileSize = (video.fileSize / 1024 / 1024).toStringAsFixed(2);
            final dateTime = video.downloadedAt.toString().split('.')[0];

            return Container(
              margin: const EdgeInsets.only(bottom: 16.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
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
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header with icon and info
                        Row(
                          children: [
                            // Video Icon
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: const Color(0xFF6B5FFF).withOpacity(0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.video_file,
                                color: Color(0xFF6B5FFF),
                                size: 32,
                              ),
                            ),
                            const SizedBox(width: 16),
                            
                            // Video Info
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    video.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF1A1A1A),
                                      letterSpacing: 0.1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.storage,
                                        size: 14,
                                        color: Colors.grey[500],
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '$fileSize MB',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey[600],
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Icon(
                                        Icons.calendar_today,
                                        size: 14,
                                        color: Colors.grey[500],
                                      ),
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          dateTime,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.grey[600],
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                          maxLines: 1,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        
                        // Action Buttons
                        Row(
                          children: [
                            // Play Button
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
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
                                icon: const Icon(Icons.play_arrow, size: 20),
                                label: const Text('Play'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6B5FFF),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            
                            // Delete Button
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      backgroundColor: Colors.white,
                                      contentPadding: const EdgeInsets.all(32),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          // Warning Icon
                                          Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.red.withOpacity(0.1),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Icon(
                                              Icons.delete_outline,
                                              size: 44,
                                              color: Colors.red[600],
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          
                                          // Title
                                          const Text(
                                            'Delete Video?',
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF1A1A1A),
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 12),
                                          
                                          // Message
                                          Text(
                                            'This action cannot be undone. The video file will be permanently deleted.',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey[700],
                                              height: 1.5,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          const SizedBox(height: 28),
                                          
                                          // Buttons
                                          Row(
                                            children: [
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
                                                    'Cancel',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                      color: Color(0xFF6B5FFF),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () {
                                                    downloadManager.deleteVideo(video);
                                                    Navigator.pop(context);
                                                    AppAlerts.showSuccess(
                                                      context,
                                                      message: 'Video deleted successfully',
                                                    );
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.red[600],
                                                    padding: const EdgeInsets.symmetric(vertical: 12),
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(10),
                                                    ),
                                                    elevation: 0,
                                                  ),
                                                  child: const Text(
                                                    'Delete',
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.white,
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
                                },
                                icon: const Icon(Icons.delete_outline, size: 20),
                                label: const Text('Delete'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.red.withOpacity(0.1),
                                  foregroundColor: Colors.red[700],
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  elevation: 0,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}


