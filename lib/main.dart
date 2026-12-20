import 'package:flutter/material.dart';
import 'package:media_kit/media_kit.dart';

import 'screens/home_screen.dart';
import 'services/storage.dart';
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
        darkTheme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorSchemeSeed: const Color(0xFF00B4D8),
        ),
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF00B4D8),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
