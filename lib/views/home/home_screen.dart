import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/home_controller.dart';
import '../../core/theme/app_theme.dart';
import '../../core/api_service.dart';
import '../../controllers/auth_controller.dart';
import 'widgets/movie_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.put(HomeController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('CineSelect', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          Obx(() {
            final authController = Get.find<AuthController>();
            final user = authController.currentUser.value;
            final profileUrl = user?.profileUrl;
            
            return Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: GestureDetector(
                onTap: () => Get.toNamed('/profile'), // Optional: go to profile
                child: CircleAvatar(
                  radius: 16,
                  backgroundColor: AppTheme.surfaceHighlight,
                  backgroundImage: profileUrl != null
                      ? NetworkImage('${ApiService.baseUrl}$profileUrl')
                      : const NetworkImage('https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=100') as ImageProvider,
                ),
              ),
            );
          })
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
        }

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFeaturedCarousel(controller),
              const SizedBox(height: 24),
              _buildCategoryChips(controller),
              const SizedBox(height: 32),
              _buildSectionTitle('Recommended for You'),
              const SizedBox(height: 16),
              _buildMovieHorizontalList(controller.recommendedMovies),
              const SizedBox(height: 32),
              _buildSectionTitle('Trending Now'),
              const SizedBox(height: 16),
              _buildMovieHorizontalList(controller.trendingMovies),
              const SizedBox(height: 48), // Bottom padding
            ],
          ),
        );
      }),
    );
  }

  Widget _buildFeaturedCarousel(HomeController controller) {
    if (controller.featuredMovies.isEmpty) {
      return Container(
        height: 400,
        color: AppTheme.surface,
        child: const Center(child: Text("No featured movies available")),
      );
    }
    final featured = controller.featuredMovies.first; 
    return Container(
      height: 400,
      width: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: NetworkImage(featured.backdropUrl),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.4), BlendMode.darken),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, AppTheme.background.withOpacity(0.8), AppTheme.background],
            stops: const [0.4, 0.8, 1.0],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                featured.title,
                style: Get.textTheme.displayLarge?.copyWith(fontSize: 40),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 16),
                  const SizedBox(width: 4),
                  Text('${featured.rating}', style: Get.textTheme.bodyMedium?.copyWith(color: Colors.white)),
                  const SizedBox(width: 16),
                  Text(featured.genres.join(' • '), style: Get.textTheme.bodyMedium?.copyWith(color: Colors.white70)),
                ],
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Play'),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final authController = Get.find<AuthController>();
                        final userId = authController.currentUser.value?.id ?? '';
                        final success = await ApiService.addToWatchHistory(userId, featured.id);
                        if (success) {
                          Get.snackbar(
                            'Added to List',
                            '${featured.title} was added to your list',
                            snackPosition: SnackPosition.BOTTOM,
                            backgroundColor: AppTheme.primary.withOpacity(0.9),
                            colorText: Colors.white,
                          );
                        }
                      },
                      icon: const Icon(Icons.add, color: Colors.white),
                      label: const Text('My List', style: TextStyle(color: Colors.white)),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.white30),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChips(HomeController controller) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: controller.categories.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final category = controller.categories[index];
          final isSelected = category == controller.selectedCategory.value;
          return GestureDetector(
            onTap: () => controller.selectCategory(category),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? AppTheme.primary : AppTheme.surfaceHighlight,
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                category,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppTheme.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Get.textTheme.headlineMedium?.copyWith(fontSize: 20)),
          TextButton(
            onPressed: () {},
            child: const Text('See All', style: TextStyle(color: AppTheme.textSecondary)),
          ),
        ],
      ),
    );
  }

  Widget _buildMovieHorizontalList(List movies) {
    return SizedBox(
      height: 220,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        scrollDirection: Axis.horizontal,
        itemCount: movies.length,
        separatorBuilder: (context, index) => const SizedBox(width: 16),
        itemBuilder: (context, index) {
          return MovieCard(movie: movies[index]);
        },
      ),
    );
  }
}
