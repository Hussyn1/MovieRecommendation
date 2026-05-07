import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../core/theme/app_theme.dart';
import '../../controllers/profile_controller.dart';
import '../../controllers/auth_controller.dart';
import '../../core/api_service.dart';
import '../home/widgets/movie_card.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ProfileController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchUserProfile(),
          )
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(color: AppTheme.primary));
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 32),
              Center(
                child: Column(
                  children: [
                    Stack(
                      children: [
                        Obx(() {
                          final user = Get.find<AuthController>().currentUser.value;
                          final profileUrl = user?.profileUrl;
                          
                          return CircleAvatar(
                            radius: 60,
                            backgroundColor: AppTheme.surfaceHighlight,
                            backgroundImage: profileUrl != null
                                ? NetworkImage('${ApiService.baseUrl}$profileUrl')
                                : const NetworkImage('https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&q=80&w=200') as ImageProvider,
                            child: Get.find<AuthController>().isLoading.value
                                ? const CircularProgressIndicator(color: AppTheme.primary)
                                : null,
                          );
                        }),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: () => Get.find<AuthController>().updateProfileImage(),
                            child: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: const BoxDecoration(
                                color: AppTheme.primary,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      Get.find<AuthController>().currentUser.value?.name ?? 'Guest',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                    ),
                    Text(
                      Get.find<AuthController>().currentUser.value?.email ?? '',
                      style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildStatColumn(controller.watchHistory.length.toString(), 'Watched'),
                  _buildStatColumn('48', 'Saved'),
                  _buildStatColumn('240h', 'Watch Time'),
                ],
              ),
              const SizedBox(height: 40),
              const Text(
                'My List',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 16),
              if (controller.watchHistory.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Text('Your list is empty. Start adding movies!', 
                      style: TextStyle(color: AppTheme.textSecondary)),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                  ),
                  itemCount: controller.watchHistory.length,
                  itemBuilder: (context, index) {
                    return MovieCard(movie: controller.watchHistory[index]);
                  },
                ),
              const SizedBox(height: 40),
              const Text(
                'Settings',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
              ),
              const SizedBox(height: 16),
              _buildSettingsItem(Icons.person_outline, 'Account Settings'),
              _buildSettingsItem(Icons.settings_outlined, 'App Preferences'),
              _buildSettingsItem(Icons.logout, 'Log Out', isPrimary: true, onTap: () {
                Get.find<AuthController>().logout();
              }),
              const SizedBox(height: 32),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textPrimary)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }

  Widget _buildSettingsItem(IconData icon, String title, {bool isPrimary = false, VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: ListTile(
        leading: Icon(icon, color: isPrimary ? AppTheme.primary : AppTheme.textPrimary),
        title: Text(title, style: TextStyle(
          color: isPrimary ? AppTheme.primary : AppTheme.textPrimary, 
          fontWeight: isPrimary ? FontWeight.w600 : FontWeight.w500
        )),
        trailing: const Icon(Icons.arrow_forward_ios, color: AppTheme.textSecondary, size: 16),
        tileColor: AppTheme.surfaceHighlight.withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        onTap: onTap ?? () {},
      ),
    );
  }
}
