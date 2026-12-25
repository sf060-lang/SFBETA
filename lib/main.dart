import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart';

import 'l10n/l10n.dart';
import 'screens/home_screen.dart';
import 'screens/whats_new_screen.dart';
import 'services/storage.dart';
import 'theme.dart';
import 'state/iptv_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  MediaKit.ensureInitialized();
  final controller = IptvController(Storage(), appUpdates: true)..init();
  runApp(SfBetaApp(controller: controller));
}

class SfBetaApp extends StatelessWidget {
  final IptvController controller;
  const SfBetaApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return IptvScope(
      controller: controller,
      child: LanguageScope(
          child: MaterialApp(
        title: 'SFBETA',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        darkTheme: buildTheme(),
        theme: buildTheme(),
        // TV kumandası: yukarı/aşağı oklar yazı alanlarında da bir sonraki
        // öğeye geçer; OK (select) tuşu seçili öğeyi açar.
        builder: (context, child) => LanguageDirection(
            child: Shortcuts(
          shortcuts: const <ShortcutActivator, Intent>{
            SingleActivator(LogicalKeyboardKey.arrowUp): DirectionalFocusIntent(
                TraversalDirection.up,
                ignoreTextFields: false),
            SingleActivator(LogicalKeyboardKey.arrowDown):
                DirectionalFocusIntent(TraversalDirection.down,
                    ignoreTextFields: false),
            SingleActivator(LogicalKeyboardKey.select): ActivateIntent(),
            SingleActivator(LogicalKeyboardKey.gameButtonA): ActivateIntent(),
          },
          child: child!,
        )),
        home: const WhatsNewGate(child: HomeScreen()),
      )),
    );
  }
}
