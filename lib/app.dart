import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'data/app_state.dart';
import 'features/splash/splash_screen.dart';

class JigsawApp extends StatefulWidget {
  const JigsawApp({super.key});

  @override
  State<JigsawApp> createState() => _JigsawAppState();
}

class _JigsawAppState extends State<JigsawApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Pause music when the app goes to the background.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!app.ready) return;
    app.audio.setAppActive(state == AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Jigsaw Puzzle Classic 2D',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: const SplashScreen(),
    );
  }
}
