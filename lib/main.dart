import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:app_links/app_links.dart';
import 'package:media_kit/media_kit.dart';
import 'screens/home_screen.dart';
import 'screens/player_screen.dart';
import 'providers/deep_link_provider.dart';
import 'providers/download_manager_provider.dart';
import 'providers/watch_history_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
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
        title: 'DirectFlow Player',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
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
