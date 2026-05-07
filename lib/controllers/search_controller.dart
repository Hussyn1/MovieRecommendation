import 'package:get/get.dart';
import '../models/movie.dart';
import '../core/api_service.dart';

class SearchScreenController extends GetxController {
  var searchResults = <Movie>[].obs;
  var isLoading = false.obs;
  var searchQuery = ''.obs;
  
  @override
  void onInit() {
    super.onInit();
    // Idiomatic GetX debounce: listens to searchQuery changes and waits 500ms before executing
    debounce(searchQuery, (query) {
      if (query.isEmpty) {
        searchResults.clear();
      } else {
        searchMovies(query);
      }
    }, time: const Duration(milliseconds: 500));
  }

  void onSearchChanged(String query) {
    // Just update the reactive string. The debounce worker handles the rest!
    searchQuery.value = query;
  }

  Future<void> searchMovies(String query) async {
    isLoading(true);
    try {
      final results = await ApiService.searchMovies(query);
      searchResults.value = results;
    } catch (e) {
      print('Search error: $e');
    } finally {
      isLoading(false);
    }
  }
}
