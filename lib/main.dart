import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ustasindann_app/screens/role_selection_page.dart';
import 'package:ustasindann_app/core/theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: AppTheme.themeNotifier,
      builder: (_, ThemeMode currentMode, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Ustasından',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: currentMode,

          // ── Türkçe Locale & Yerelleştirme ──────────────────────────────
          locale: const Locale('tr', 'TR'),
          supportedLocales: const [
            Locale('tr', 'TR'),
            Locale('en', 'US'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,   // Material widget etiketleri TR
            GlobalWidgetsLocalizations.delegate,    // Metin yönü (LTR)
            GlobalCupertinoLocalizations.delegate,  // Cupertino widget etiketleri TR
          ],

          home: const RoleSelectionPage(),
        );
      },
    );
  }
}