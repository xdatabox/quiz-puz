import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:io' show Platform;
import 'design_system.dart';
import 'home_screen.dart';
import 'services/phone_number_service.dart';
import 'services/notification_service.dart';
import 'services/language_service.dart';
import 'l10n/app_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize cross-platform services
  await _initializePlatformServices();

  // Configure system UI overlay style (only on mobile platforms)
  if (!kIsWeb) {
    try {
      if (Platform.isAndroid || Platform.isIOS) {
        SystemChrome.setSystemUIOverlayStyle(
          const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
            systemNavigationBarColor: Colors.transparent,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
        );

        // Enable landscape mode for tablets
        SystemChrome.setPreferredOrientations([
          DeviceOrientation.portraitUp,
          DeviceOrientation.portraitDown,
          DeviceOrientation.landscapeLeft,
          DeviceOrientation.landscapeRight,
        ]);
      }
    } catch (e) {
      // print('Platform detection error: $e');
    }
  }

  runApp(const MyApp());
}

/// Initialize platform-specific services
Future<void> _initializePlatformServices() async {
  try {
    // Initialize notifications
    await NotificationService().initialize();
    // print('Cross-platform services initialized successfully');
  } catch (e) {
    // print('Error initializing platform services: $e');
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Locale? _locale;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final locale = await LanguageService.getCurrentLanguage();
    setState(() {
      _locale = locale;
    });
  }

  void _changeLanguage(Locale locale) {
    setState(() {
      _locale = locale;
    });
    LanguageService.setLanguage(locale);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'QuizMaster Pro',
      theme: ThemeProvider.lightTheme,
      darkTheme: ThemeProvider.darkTheme,
      themeMode: ThemeMode.light, // Can be controlled by user preference
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: LanguageService.supportedLocales,
      home: AppInitializer(onLanguageChanged: _changeLanguage),
      debugShowCheckedModeBanner: false,
      builder: (context, child) {
        return ScrollConfiguration(
          behavior: const ScrollBehavior().copyWith(
            physics: const BouncingScrollPhysics(),
            scrollbars: false,
          ),
          child: child!,
        );
      },
    );
  }
}

class AppInitializer extends StatefulWidget {
  final Function(Locale) onLanguageChanged;

  const AppInitializer({super.key, required this.onLanguageChanged});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  final PhoneNumberService _phoneService = PhoneNumberService();

  @override
  void initState() {
    super.initState();
    _checkUserStatus();
  }

  Future<void> _checkUserStatus() async {
    // Small delay for splash effect
    await Future.delayed(const Duration(milliseconds: 500));

    final isFirstTime = await _phoneService.isFirstTimeUser();
    final Widget targetScreen;

    if (isFirstTime) {
      // First time user - skip phone number registration and go directly to home
      await _phoneService.setFirstTimeUser(false);
      targetScreen = const HomeScreen();
    } else {
      // Returning user - go directly to home
      targetScreen = const HomeScreen();
    }

    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => targetScreen),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundPrimary,
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient),
        child: Container(
          decoration: BoxDecoration(gradient: AppTheme.dynamicSmokyGradient),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App logo or loading indicator
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primary),
                ),
                const SizedBox(height: 20),
                Text(
                  context.mounted && AppLocalizations.of(context) != null
                      ? AppLocalizations.of(context)!.appTitle
                      : 'QuizMaster Pro',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
