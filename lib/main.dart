import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'utils/language_provider.dart';
import 'screens/splash_screen.dart';
import 'services/tts_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await TtsService.init();

  final langProvider = LanguageProvider();
  await langProvider.loadSavedLanguage();

  runApp(
    ChangeNotifierProvider(
      create: (_) => LanguageProvider(),
      child: const SehatDostApp(),
    ),
  );
}

class SehatDostApp extends StatelessWidget {
  const SehatDostApp({super.key});

  @override
  Widget build(BuildContext context) {
    final langProvider = context.watch<LanguageProvider>();
    final isUrdu = langProvider.isUrdu;

    return MaterialApp(
      title: 'Sehat Dost',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B8A5A),
        ),
        useMaterial3: true,
        fontFamily: isUrdu ? 'JameelNoori' : null,
        textTheme: TextTheme(
          displayLarge: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 36 : 32,
            height: isUrdu ? 2.0 : 1.2,
          ),
          displayMedium: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 30 : 26,
            height: isUrdu ? 2.0 : 1.2,
          ),
          headlineLarge: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 28 : 24,
            height: isUrdu ? 2.0 : 1.2,
          ),
          headlineMedium: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 24 : 20,
            height: isUrdu ? 2.0 : 1.2,
          ),
          titleLarge: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 22 : 18,
            height: isUrdu ? 2.0 : 1.2,
          ),
          bodyLarge: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 20 : 16,
            height: isUrdu ? 2.0 : 1.4,
          ),
          bodyMedium: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 18 : 14,
            height: isUrdu ? 2.0 : 1.4,
          ),
          bodySmall: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 16 : 12,
            height: isUrdu ? 2.0 : 1.4,
          ),
          labelLarge: TextStyle(
            fontFamily: isUrdu ? 'JameelNoori' : null,
            fontSize: isUrdu ? 20 : 16,
            height: isUrdu ? 2.0 : 1.4,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}