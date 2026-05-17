import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:sample/core/theme/app_theme.dart';
import 'package:sample/core/services/service_locator.dart';
import 'package:sample/core/services/theme_service.dart';
import 'package:sample/core/services/localization_service.dart';
import 'package:sample/features/auth/logic/auth_controller.dart';
import 'package:sample/features/home/logic/home_controller.dart';
import 'package:sample/core/routes/app_router.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'l10n/app_localizations.dart';
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Setup dependency injection
  await setupServiceLocator();
  
  // Initialize theme service
  await getIt<ThemeService>().initialize();
  
  // Initialize localization service
  await getIt<LocalizationService>().initialize();
  
  final authController = getIt<AuthController>();
  // Start listening to Firebase auth state BEFORE the router evaluates its
  // redirect — otherwise authState stays AuthState.initial and the splash
  // screen never advances.
  authController.initializeAuth();

  final appRouter = AppRouter(authController);
  runApp(MyApp(appRouter: appRouter, authController: authController));
}

class MyApp extends StatelessWidget {
  final AppRouter appRouter;
  final AuthController authController;
  const MyApp({super.key, required this.appRouter, required this.authController});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Theme Service Provider
        ChangeNotifierProvider<ThemeService>(
          create: (_) => getIt<ThemeService>(),
        ),
        // Localization Service Provider
        ChangeNotifierProvider<LocalizationService>(
          create: (_) => getIt<LocalizationService>(),
        ),
        // Auth Controller Provider — reuse the already-initialized instance
        ChangeNotifierProvider<AuthController>.value(
          value: authController,
        ),
        // Home Controller Provider
        ChangeNotifierProvider<HomeController>(
          create: (_) => getIt<HomeController>(),
        ),
      ],
      child: Consumer2<ThemeService, LocalizationService>(
        builder: (context, themeService, localizationService, _) {
          return MaterialApp.router(
            title: 'Flutter Auth',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.getLightTheme(),
            darkTheme: AppTheme.getDarkTheme(),
            themeMode: themeService.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            locale: localizationService.locale,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en'),
              Locale('si'),
              Locale('ta'),
            ],
            routerConfig: appRouter.router,
          );
        },
      ),
    );
  }
}

