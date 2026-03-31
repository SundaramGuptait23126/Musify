import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../providers/auth_provider.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'edit_profile_screen.dart';
import 'settings_screen.dart';
import 'playlists_screen.dart';
import '../models/user_model.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(userProvider);
    final authService = ref.read(authServiceProvider);

    return Scaffold(
      backgroundColor: Colors.black, // Pure black as per screenshot
      body: SafeArea(
        child: userAsync.when(
          data: (user) {
            if (user == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(LucideIcons.userPlus, size: 80, color: AppTheme.neonGreen),
                    const SizedBox(height: 24),
                    const Text(
                      'Welcome to Musify!',
                      style: TextStyle(color: AppTheme.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap below to set up your profile.',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: () async {
                        final currentUser = Supabase.instance.client.auth.currentUser;
                        if (currentUser != null) {
                          await authService.syncProfile(currentUser);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.neonGreen,
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        elevation: 8,
                        shadowColor: AppTheme.neonGreen.withAlpha(100),
                      ),
                      child: const Text('Set Up Profile', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () async => await authService.logout(),
                      child: const Text('Logout', style: TextStyle(color: AppTheme.textSecondary)),
                    ),
                  ],
                ),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildAvatarSection(context, user),
                  const SizedBox(height: 28),
                  _buildUserDetails(user),
                  const SizedBox(height: 32),
                  _buildStatRow(context, user),
                  const SizedBox(height: 40),
                  
                  // Menu Items as per screenshot
                  _buildOptionCard(
                    icon: LucideIcons.user,
                    title: 'Edit Profile',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
                      );
                    },
                  ),
                  _buildOptionCard(
                    icon: LucideIcons.bell,
                    title: 'Notifications',
                    onTap: () {
                       _showComingSoonSnackBar(context, 'Notifications');
                    },
                  ),
                  _buildOptionCard(
                    icon: LucideIcons.shield,
                    title: 'Privacy & Security',
                    onTap: () {
                       _showComingSoonSnackBar(context, 'Privacy & Security');
                    },
                  ),
                  _buildOptionCard(
                    icon: LucideIcons.helpCircle,
                    title: 'Settings',
                    onTap: () {
                       Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SettingsScreen()),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Logout Card with red accent
                  _buildOptionCard(
                    icon: LucideIcons.logOut,
                    title: 'Log Out',
                    textColor: const Color(0xFFFF5555), // Red-orange accent
                    iconColor: const Color(0xFFFF5555),
                    onTap: () async {
                      _showLogoutDialog(context, authService);
                    },
                  ),
                  
                  const SizedBox(height: 100),
                ],
              ),
            );
          },
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.neonGreen),
          ),
          error: (err, stack) => Center(
            child: Text('Error: $err', style: const TextStyle(color: Colors.red)),
          ),
        ),
      ),
    );
  }

  Widget _buildAvatarSection(BuildContext context, UserModel user) {
    return Center(
      child: Stack(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.neonGreen, width: 2),
            ),
            child: CircleAvatar(
              radius: 65,
              backgroundColor: AppTheme.surface,
              backgroundImage: (user.profileImage != null && user.profileImage!.isNotEmpty)
                  ? NetworkImage(user.profileImage!)
                  : null,
              child: (user.profileImage == null || user.profileImage!.isEmpty)
                  ? const Icon(LucideIcons.user, size: 55, color: AppTheme.neonGreen)
                  : null,
            ),
          ),
          Positioned(
            bottom: 5,
            right: 5,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditProfileScreen(user: user)),
                );
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFF1A1A1A), // Dark circular background for icon
                  shape: BoxShape.circle,
                ),
                child: const Icon(LucideIcons.camera, size: 18, color: AppTheme.neonGreen),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserDetails(UserModel user) {
    final name = user.name;
    return Column(
      children: [
        Text(
          name.isNotEmpty ? name : 'Musify User',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          user.email,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: AppTheme.neonGreen.withAlpha(30),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.neonGreen.withAlpha(50)),
          ),
          child: const Text(
            'Premium Member',
            style: TextStyle(
              color: AppTheme.neonGreen,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, UserModel user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStat(context, 'Playlists', user.playlistsCount.toString()),
        _buildStat(context, 'Followers', user.followersCount.toString()),
        _buildStat(context, 'Following', user.followingCount.toString()),
      ],
    );
  }

  Widget _buildStat(BuildContext context, String label, String value) {
    return GestureDetector(
      onTap: label == 'Playlists' 
        ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlaylistsScreen()))
        : () => _showComingSoonSnackBar(context, label),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22, 
              fontWeight: FontWeight.bold, 
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14, 
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOptionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? textColor,
    Color? iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF121212), // Dark card surface
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, color: iconColor ?? AppTheme.neonGreen, size: 24),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? AppTheme.textPrimary,
            fontWeight: FontWeight.w500,
            fontSize: 16,
          ),
        ),
        trailing: const Icon(LucideIcons.chevronRight, size: 20, color: Color(0xFF404040)),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, AuthService authService) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Are you sure you want to logout?', style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await authService.logout();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5555),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }
  void _showComingSoonSnackBar(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.surface,
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
