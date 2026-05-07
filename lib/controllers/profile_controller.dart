import 'package:get/get.dart';
import 'package:movie_recommendation_app/controllers/auth_controller.dart';
import '../models/movie.dart';
import '../core/api_service.dart';

class ProfileController extends GetxController {
  var watchHistory = <Movie>[].obs;
  var isLoading = true.obs;
  var userName = 'Jane Doe'.obs;
  var userEmail = 'jane@example.com'.obs;

  @override
  void onInit() {
    super.onInit();
    fetchUserProfile();
  }

  void fetchUserProfile() async {
    isLoading(true);
    try {
      // 1. Fetch user watch history
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id ?? '';
      final history = await ApiService.getUserWatchHistory(userId);
      watchHistory.value = history;
      
      // 2. We could also fetch user details here if we had an endpoint for it
      // For now we keep mock names but real history
    } catch (e) {
      print('Error loading profile: $e');
    } finally {
      isLoading(false);
    }
  }
}
