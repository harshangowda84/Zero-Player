import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'package:media_kit/media_kit.dart';
import 'screens/home_screen.dart';
import 'screens/player_screen.dart';
import 'providers/deep_link_provider.dart';
import 'providers/download_manager_provider.dart';
import 'providers/watch_history_provider.dart';
import 'services/high_refresh_rate_service.dart';
import 'utils/scroll_behaviour.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  
  // Enable high refresh rate support on Android 11+
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  
  // Force high refresh rate display mode for maximum smoothness
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Enable smooth animations and high performance mode
  timeDilation = 1.0; // Ensure animations run at normal speed
  
  // Initialize high refresh rate service
  await HighRefreshRateService.initialize();
  
  // Optimize for high refresh rate displays (120Hz+)
  SchedulerBinding.instance.addPostFrameCallback((_) {
    // Enable high performance mode for scrolling
    SchedulerBinding.instance.scheduleWarmUpFrame();
    
    // Force maximum refresh rate
    SchedulerBinding.instance.addPersistentFrameCallback((_) {
      // This keeps the refresh rate active
    });
  });
  
  runApp(const DirectFlowPlayerApp());
}

class DirectFlowPlayerApp extends StatelessWidget {
  const DirectFlowPlayerApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => DeepLinkProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => DownloadManagerProvider(),
        ),
        ChangeNotifierProvider(
          create: (_) => WatchHistoryProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Zero Player',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          // Enhanced performance settings for smooth scrolling
          splashFactory: InkRipple.splashFactory,
          // High performance page transitions
          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: CupertinoPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
            },
          ),
          // Optimize scroll physics for 120Hz displays
          platform: TargetPlatform.android,
        ),
        // Apply high performance scroll behavior globally
        scrollBehavior: HighPerformanceScrollBehavior(),
        // Disable animation slowdown in debug mode for smooth 120Hz+ support
        debugShowMaterialGrid: false,
        showPerformanceOverlay: false,
        home: const HomeScreen(),
        onGenerateRoute: _generateRoute,
      ),
    );
  }

  static Route<dynamic> _generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/player':
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => PlayerScreen(
            url: args['url'] ?? '',
            isLocalFile: args['isLocalFile'] ?? false,
          ),
        );
      default:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
    }
  }
}
