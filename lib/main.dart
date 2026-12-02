import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'screens/lobby_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const ITBrainApp());
}

typedef MyApp = ITBrainApp;

class ITBrainApp extends StatelessWidget {
  const ITBrainApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF7DB7F5);
    const blackColor = Color(0xFF111111);
    const scaffoldBgColor = Color(0xFFF4F8FE);
    const borderColor = Color(0xFFE3EAF3);

    final colorScheme = const ColorScheme.light(
      primary: primaryColor,
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCEBFB),
      onPrimaryContainer: Color(0xFF00355D),
      secondary: blackColor,
      onSecondary: Colors.white,
      secondaryContainer: Color(0xFFE5E2E1),
      onSecondaryContainer: Color(0xFF1C1B1B),
      tertiary: Color(0xFF4CAF82),
      onTertiary: Colors.white,
      tertiaryContainer: Color(0xFF4AAD80),
      onTertiaryContainer: Color(0xFF003B26),
      error: Color(0xFFBA1A1A),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: blackColor,
      outline: Color(0xFF717782),
      outlineVariant: borderColor,
    );

    final textTheme = TextTheme(
      displayLarge: GoogleFonts.poppins(fontSize: 40, fontWeight: FontWeight.w700, height: 1.2, color: blackColor),
      displayMedium: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, height: 1.2, color: blackColor),
      displaySmall: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w600, height: 1.2, color: blackColor),
      headlineLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w600, height: 1.2, color: blackColor),
      headlineMedium: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      headlineSmall: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      titleLarge: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      titleMedium: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      bodyLarge: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, height: 1.3, color: blackColor),
      bodyMedium: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, height: 1.3, color: blackColor),
      bodySmall: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, height: 1.3, color: const Color(0xFF5B6470)),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      labelMedium: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, height: 1.25, color: blackColor),
      labelSmall: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600, height: 1.25, color: const Color(0xFF5B6470)),
    );

    final theme = ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBgColor,
      textTheme: textTheme,
      cardTheme: const CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: Color(0x145A9FE8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: borderColor, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: blackColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
          textStyle: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w600, height: 1.25),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: blackColor,
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: borderColor, width: 1.5),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, height: 1.25),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, height: 1.25),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          textStyle: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, height: 1.25),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: primaryColor, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFBA1A1A)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFBA1A1A), width: 1.5),
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: blackColor,
        titleTextStyle: GoogleFonts.poppins(
          color: blackColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        iconTheme: const IconThemeData(color: blackColor),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: const Color(0xFFDCEBFB),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: borderColor, width: 1),
        ),
        labelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          height: 1.25,
          color: blackColor,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: primaryColor,
        linearTrackColor: borderColor,
        circularTrackColor: borderColor,
      ),
    );

    return MaterialApp(
      title: 'ITBrain',
      debugShowCheckedModeBanner: false,
      theme: theme,
      // On a wide web window the app is kept phone-sized and centered.
      builder: (context, child) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: child,
        ),
      ),
      home: StreamBuilder<User?>(
        stream: AuthService().authChanges,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return snapshot.hasData ? const LobbyScreen() : const LoginScreen();
        },
      ),
    );
  }
}
