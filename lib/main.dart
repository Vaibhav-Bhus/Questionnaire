import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/app_colors.dart';
import 'core/constants/app_strings.dart';
import 'core/repositories/repository_interfaces.dart';
import 'core/routes/app_pages.dart';
import 'core/routes/app_routes.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/questionnaire_repository.dart';
import 'services/auth_service.dart';
import 'services/local_storage_service.dart';
import 'services/location_service.dart';
import 'services/network_service.dart';
import 'services/seeder_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for offline-first local storage
  await Hive.initFlutter();

  // Initialize Firebase asynchronously with graceful catching
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint(
      "Firebase init failed: $e, you might need to run flutterfire configure",
    );
  }

  // Inject Singleton Services into GetX memory (order matters — storage first)
  await Get.putAsync<LocalStorageService>(
    () async => LocalStorageService().init(),
    permanent: true,
  );
  Get.put(AuthService(), permanent: true);
  Get.put(LocationService(), permanent: true);
  Get.put(NetworkService(), permanent: true);
  Get.put(SeederService(), permanent: true);

  // Inject Repositories (SOLID - Depend on Abstractions)
  Get.put<IAuthRepository>(AuthRepository(), permanent: true);
  Get.put<IQuestionnaireRepository>(QuestionnaireRepository(), permanent: true);

  // Read instantaneous cache user instance to skip login screen if possible.
  final String initialRoute = FirebaseAuth.instance.currentUser != null
      ? Routes.home
      : Routes.login;

  runApp(MyApp(initialRoute: initialRoute));
}

class MyApp extends StatelessWidget {
  final String initialRoute;

  const MyApp({super.key, required this.initialRoute});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: AppStrings.appName,
      theme: AppColors.lightTheme,
      initialRoute: initialRoute,
      getPages: AppPages.pages,
      debugShowCheckedModeBanner: false,
    );
  }
}
