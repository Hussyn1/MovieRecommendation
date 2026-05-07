import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../controllers/community_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../core/api_service.dart';
import '../../core/theme/app_theme.dart';

class CommunityScreen extends StatelessWidget {
  final CommunityController controller = Get.put(CommunityController());
  final AuthController authController = Get.find<AuthController>();

  CommunityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('Community Reviews', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.background,
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primary,
        onPressed: () => _showCreatePostDialog(context),
        child: const Icon(Icons.add_comment_rounded, color: Colors.white),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
        }

        if (controller.posts.isEmpty) {
          return const Center(
            child: Text(
              "No posts yet. Be the first to share!",
              style: TextStyle(color: Colors.white70, fontSize: 16),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.fetchPosts,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: controller.posts.length,
            itemBuilder: (context, index) {
              final post = controller.posts[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with User Info
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppTheme.primary.withOpacity(0.2),
                            backgroundImage: post.userProfileUrl != null
                                ? NetworkImage('${ApiService.baseUrl}${post.userProfileUrl}')
                                : null,
                            child: post.userProfileUrl == null
                                ? Text(
                                    post.userName[0].toUpperCase(),
                                    style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                                  )
                                : null,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.userName,
                                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                Text(
                                  DateFormat('MMM d, yyyy • HH:mm').format(post.timestamp),
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.star, color: Colors.amber, size: 16),
                                const SizedBox(width: 4),
                                Text(
                                  post.rating.toString(),
                                  style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    // Movie Review Section (With Image)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (post.posterUrl != null)
                          Padding(
                            padding: const EdgeInsets.only(left: 16, bottom: 16, right: 12),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                post.posterUrl!,
                                width: 80,
                                height: 120,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  width: 80,
                                  height: 120,
                                  color: AppTheme.surfaceHighlight,
                                  child: const Icon(Icons.movie_outlined, color: Colors.white24),
                                ),
                              ),
                            ),
                          ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              left: post.posterUrl == null ? 16 : 0, 
                              right: 16, 
                              bottom: 16
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.movieTitle,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  post.reviewText,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.4),
                                  maxLines: 4,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      }),
    );
  }

  void _showCreatePostDialog(BuildContext context) {
    if (authController.token.isEmpty) {
      Get.snackbar("Login Required", "Please login to share your thoughts!");
      return;
    }

    final titleController = TextEditingController();
    final reviewController = TextEditingController();
    double rating = 5.0;

    Get.dialog(
      AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text("Share a Review", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration("Movie Title"),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reviewController,
                maxLines: 4,
                style: const TextStyle(color: Colors.white),
                decoration: _inputDecoration("What did you think?"),
              ),
              const SizedBox(height: 16),
              const Text("Rating", style: TextStyle(color: AppTheme.textSecondary)),
              StatefulBuilder(builder: (context, setDialogState) {
                return Slider(
                  value: rating,
                  min: 0,
                  max: 5,
                  divisions: 50,
                  label: rating.toString(),
                  activeColor: AppTheme.primary,
                  inactiveColor: AppTheme.surfaceHighlight,
                  onChanged: (val) => setDialogState(() => rating = double.parse(val.toStringAsFixed(1))),
                );
              }),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text("Cancel", style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty && reviewController.text.isNotEmpty) {
                controller.createPost(titleController.text, reviewController.text, rating);
              }
            },
            child: const Text("Post"),
          ),
        ],
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: AppTheme.textSecondary),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.surfaceHighlight),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primary),
      ),
      filled: true,
      fillColor: AppTheme.surfaceHighlight.withOpacity(0.5),
    );
  }
}
