import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'views/splash_screen_ui.dart';

void main() {
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const FlutterCarInstallmentApp());
}

class FlutterCarInstallmentApp extends StatelessWidget {
  const FlutterCarInstallmentApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        surface: pageBackground,
      ),
      scaffoldBackgroundColor: pageBackground,
      visualDensity: VisualDensity.standard,
    );

    return MaterialApp(
      title: appTitle,
      debugShowCheckedModeBanner: false,
      theme: theme.copyWith(
        textTheme: GoogleFonts.kanitTextTheme(
          theme.textTheme.copyWith(
            titleLarge: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w400,
            ),
            headlineSmall: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
            headlineMedium: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
            displaySmall: const TextStyle(
              fontSize: 46,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
      home: const SplashScreenUi(),
    );
  }
}
