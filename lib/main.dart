import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'domain/home_controller.dart';
import 'ui/home_screen.dart';

void main() => runApp(const BaytApp());

class BaytApp extends StatefulWidget {
  const BaytApp({super.key, this.initialLocale = const Locale('ar')});
  final Locale initialLocale;

  @override
  State<BaytApp> createState() => _BaytAppState();
}

class _BaytAppState extends State<BaytApp> {
  final _home = HomeController();
  late Locale _locale = widget.initialLocale;

  @override
  void dispose() {
    _home.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Bayt',
      debugShowCheckedModeBanner: false,
      locale: _locale,
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        fontFamily: 'Cairo',
        scaffoldBackgroundColor: plaster,
        colorScheme:
            ColorScheme.fromSeed(seedColor: plum, surface: plaster, onSurface: ink),
      ),
      home: HomeScreen(
        home: _home,
        onToggleLanguage: () => setState(() {
          _locale = Locale(_locale.languageCode == 'ar' ? 'en' : 'ar');
        }),
      ),
    );
  }
}
