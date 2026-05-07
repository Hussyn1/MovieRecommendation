import 'package:get/get.dart';
import 'package:movie_recommendation_app/controllers/auth_controller.dart';
import '../models/movie.dart';
import '../core/api_service.dart';

class HomeController extends GetxController {
  var featuredMovies = <Movie>[].obs;
  var recommendedMovies = <Movie>[].obs;
  var allTrendingMovies = <Movie>[]; // Store the full list to filter from
  var trendingMovies = <Movie>[].obs;
  var categories = ['All', 'Action', 'Sci-Fi', 'Drama', 'Horror', 'Comedy'].obs;
  var selectedCategory = 'All'.obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMovies();
  }

  void fetchMovies() async {
    isLoading(true);

    try {
      final movies = await ApiService.getMovies();

      if (movies.isNotEmpty) {
        // For the sake of the demo, we'll split the fetched movies into different categories
        featuredMovies.value = movies.take(5).toList();
        allTrendingMovies = movies.skip(5).take(15).toList();
        trendingMovies.value = allTrendingMovies;
      }

      // Fetch smart recommendations from our Python backend algorithm
      final authController = Get.find<AuthController>();
      final userId = authController.currentUser.value?.id ?? '';
      final recommendations = await ApiService.getRecommendations(userId);
      if (recommendations.isNotEmpty) {
        recommendedMovies.value = recommendations;
      } else if (movies.isNotEmpty) {
        // Fallback if no recommendations (e.g. user has no history)
        recommendedMovies.value = movies.skip(15).take(10).toList();
      }
    } catch (e) {
      print('Failed to load movies: $e');
    } finally {
      isLoading(false);
    }
  }

  void selectCategory(String category) {
    selectedCategory.value = category;

    if (category == 'All') {
      trendingMovies.value = allTrendingMovies;
    } else {
      trendingMovies.value = allTrendingMovies
          .where((movie) => movie.genres.contains(category))
          .toList();
    }
  }
}
