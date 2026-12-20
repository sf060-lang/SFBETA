import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'screens/home_screen.dart';
import 'services/storage.dart';
import 'theme.dart';
import 'state/iptv_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final controller = IptvController(Storage())..init();
  runApp(SfBetaApp(controller: controller));
}

class SfBetaApp extends StatelessWidget {
  final IptvController controller;
  const SfBetaApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return IptvScope(
      controller: controller,
      child: MaterialApp(
        title: 'SFBETA',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: buildTheme(),
        theme: buildTheme(),
        home: const HomeScreen(),
      ),
    );
  }
}
