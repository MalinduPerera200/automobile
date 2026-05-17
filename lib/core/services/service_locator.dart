import 'package:get_it/get_it.dart';
import '../../features/auth/data/repositories/auth_repository.dart';
import '../../features/auth/logic/auth_controller.dart';
import '../../features/home/data/repositories/home_repository.dart';
import '../../features/home/logic/home_controller.dart';
import 'firebase_service.dart';
import 'localization_service.dart';
import 'theme_service.dart';

/// Service Locator for dependency injection
final getIt = GetIt.instance;

/// Setup all dependencies
Future<void> setupServiceLocator() async {
  // Core Services
  getIt.registerSingleton<FirebaseService>(FirebaseService());
  getIt.registerSingleton<ThemeService>(ThemeService());
  getIt.registerSingleton<LocalizationService>(LocalizationService());

  // Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepository(firebaseService: getIt<FirebaseService>()),
  );
  getIt.registerSingleton<HomeRepository>(HomeRepository());

  // Controllers
  getIt.registerSingleton<AuthController>(
    AuthController(repository: getIt<AuthRepository>()),
  );
  getIt.registerSingleton<HomeController>(
    HomeController(repository: getIt<HomeRepository>()),
  );
}
