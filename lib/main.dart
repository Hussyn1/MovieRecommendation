import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'core/theme/app_theme.dart';
import 'views/main_wrapper.dart';
import 'views/auth/login_screen.dart';
import 'controllers/auth_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.put(AuthController());

    return GetMaterialApp(
      title: 'CineSelect',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: Obx(() => authController.isAuthenticated 
          ? const MainWrapper() 
          : const LoginScreen()),
    );
  }
}
