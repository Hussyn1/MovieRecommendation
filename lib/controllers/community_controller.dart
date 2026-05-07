import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/post.dart';
import 'auth_controller.dart';
import '../core/api_service.dart';

class CommunityController extends GetxController {
  var posts = <MoviePost>[].obs;
  var isLoading = true.obs;
  // The baseUrl should be used from ApiService to keep things consistent.
  String get baseUrl => ApiService.baseUrl;

  @override
  void onInit() {
    fetchPosts();
    super.onInit();
  }

  Future<void> fetchPosts() async {
    try {
      isLoading(true);
      final response = await http.get(Uri.parse('$baseUrl/posts'));
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        posts.assignAll(data.map((json) => MoviePost.fromJson(json)).toList());
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to load posts: $e");
    } finally {
      isLoading(false);
    }
  }

  Future<void> createPost(String movieTitle, String reviewText, double rating) async {
    try {
      final authController = Get.find<AuthController>();
      if (authController.token.isEmpty) {
        Get.snackbar("Auth Error", "Please login to post");
        return;
      }

      final response = await http.post(
        Uri.parse('$baseUrl/posts'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${authController.token.value}',
        },
        body: json.encode({
          'movie_title': movieTitle,
          'review_text': reviewText,
          'rating': rating,
        }),
      );

      if (response.statusCode == 200) {
        fetchPosts(); // Refresh feed
        Get.back(); // Close dialog
        Get.snackbar("Success", "Post shared with the community!");
      } else {
        Get.snackbar("Error", "Failed to share post");
      }
    } catch (e) {
      Get.snackbar("Error", "Something went wrong: $e");
    }
  }
}
