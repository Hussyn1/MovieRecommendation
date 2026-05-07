import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../core/api_service.dart';
import '../models/user.dart';
import '../views/main_wrapper.dart';
import '../views/auth/login_screen.dart';
import 'package:image_picker/image_picker.dart';

class AuthController extends GetxController {
  final _box = GetStorage();
  final RxBool isLoading = false.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxString token = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _loadUser();
  }

  void _loadUser() {
    final userData = _box.read('user');
    final userToken = _box.read('token');
    if (userData != null && userToken != null) {
      currentUser.value = User.fromJson(userData);
      token.value = userToken;
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      final response = await ApiService.login(email, password);
      if (response != null) {
        token.value = response['token'];
        currentUser.value = User.fromJson(response['user']);
        
        // Save to storage
        _box.write('token', token.value);
        _box.write('user', response['user']);
        
        Get.offAll(() => const MainWrapper());
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(), 
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> signup(String name, String email, String password) async {
    try {
      isLoading.value = true;
      final response = await ApiService.signup(name, email, password);
      if (response != null) {
        token.value = response['token'];
        currentUser.value = User.fromJson(response['user']);
        
        // Save to storage
        _box.write('token', token.value);
        _box.write('user', response['user']);
        
        Get.offAll(() => const MainWrapper());
      }
    } catch (e) {
      Get.snackbar('Error', e.toString(),
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.withOpacity(0.1),
          colorText: Colors.red);
    } finally {
      isLoading.value = false;
    }
  }

  void logout() {
    token.value = '';
    currentUser.value = null;
    _box.remove('token');
    _box.remove('user');
    Get.offAll(() => const LoginScreen());
  }

  bool get isAuthenticated => token.value.isNotEmpty;

  Future<void> updateProfileImage() async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 50, // Compress for performance
      );

      if (image == null) return;

      isLoading.value = true;
      print('Uploading image: ${image.path}');
      final response = await ApiService.uploadProfileImage(image.path, token.value);
      
      if (response != null && response['user'] != null) {
        print('Upload successful. New profile URL: ${response['user']['profile_url']}');
        currentUser.value = User.fromJson(response['user']);
        currentUser.refresh(); // Force GetX to update observers
        _box.write('user', response['user']);
        Get.snackbar('Success', 'Profile image updated!');
      } else {
        print('Upload failed: Response was null or missing user data');
        Get.snackbar('Error', 'Failed to update profile data');
      }
    } catch (e) {
      print('Profile update error: $e');
      Get.snackbar('Error', 'Failed to upload image: $e');
    } finally {
      isLoading.value = false;
    }
  }
}
