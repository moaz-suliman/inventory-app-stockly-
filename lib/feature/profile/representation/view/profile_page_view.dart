import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:stockly/core/app_color.dart';
import 'package:stockly/feature/auth/presintation/provider/auth_provider.dart';
import 'package:stockly/feature/auth/presintation/view/login_view.dart';
import 'package:stockly/feature/profile/representation/widget/logout_dialog.dart';
import 'package:stockly/feature/profile/representation/widget/profile_menu_tile.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _onLogout(BuildContext context) async {
    final confirmed = await showLogoutDialog(context);
    if (!confirmed || !context.mounted) return;

    // Clears the tokens locally and on the server.
    await context.read<AuthProvider>().signOut();
    if (!context.mounted) return;

    // Clear the whole stack so the back button cannot return to the app.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _onAbout(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'Stockly',
      applicationVersion: 'v1.0.0',
      applicationLegalese: 'Simple Inventory Management for Small Businesses',
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            _buildUserCard(
              name: user?.fullName ?? '',
              email: user?.email ?? '',
            ),
            const SizedBox(height: 16),
            ProfileMenuTile(
              icon: Icons.info_outline,
              title: 'About Application',
              subtitle: 'Version and details',
              trailingText: 'v1.0.0',
              onTap: () => _onAbout(context),
            ),
            const SizedBox(height: 12),
            ProfileMenuTile(
              icon: Icons.logout,
              title: 'Logout',
              subtitle: 'Sign out of your account',
              color: AppColors.error,
              onTap: () => _onLogout(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserCard({required String name, required String email}) {
    // First letter of the name inside the avatar, "?" if the name is empty.
    final initial = name.trim().isEmpty ? '?' : name.trim()[0].toUpperCase();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppColors.primary,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              initial,
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: AppColors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isEmpty ? 'Unnamed user' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}