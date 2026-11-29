import 'package:flutter/material.dart';

import 'repo/store.dart';
import 'ui/root_page.dart';
import 'ui/theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppState.instance.load();
  applyDarkMode(AppState.instance.darkMode.value);
  runApp(const FuApp());
}

class FuApp extends StatelessWidget {
  const FuApp({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppState.instance;
    return ValueListenableBuilder<bool>(
      valueListenable: app.darkMode,
      builder: (context, dark, _) {
        return MaterialApp(
          title: '星命物语',
          debugShowCheckedModeBanner: false,
          theme: buildFantasyTheme(dark: dark),
          home: const RootPage(),
        );
      },
    );
  }
}
