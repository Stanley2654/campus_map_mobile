// lib/widgets/user_profil_modal.dart
import 'package:flutter/material.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';

class UserProfilModal extends StatelessWidget {
  final String userName;
  final String userRole;
  final String email;
  final String memberSince;
  final String phone;
  final String location;
  final VoidCallback onLogout;
  final VoidCallback onClose;

  const UserProfilModal({
    super.key,
    required this.userName,
    required this.userRole,
    required this.email,
    required this.memberSince,
    required this.phone,
    required this.location,
    required this.onLogout,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 500, maxHeight: 600),
        decoration: BoxDecoration(
          color: isDark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: AppColors.shadowXl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ✅ HEADER AVEC GRADIENT ROSE → CYAN (comme settings_modal.dart)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primary,     // Rose
                    AppColors.cyan,        // Cyan
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Row(
                children: [
                  // Avatar avec background blanc translucide
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Nom et rôle
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            userRole,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Bouton fermer
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),

            // CONTENT
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // ✅ SECTION INFORMATIONS PERSONNELLES
                    _buildSectionHeader('Informations personnelles', Icons.person_outline, isDark),
                    const SizedBox(height: 12),

                    // Email
                    _buildInfoTile(
                      title: 'Email',
                      value: email,
                      icon: Icons.email_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    // Membre depuis
                    _buildInfoTile(
                      title: 'Membre depuis',
                      value: memberSince,
                      icon: Icons.access_time,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    // Téléphone
                    _buildInfoTile(
                      title: 'Téléphone',
                      value: phone,
                      icon: Icons.phone_outlined,
                      isDark: isDark,
                    ),
                    const SizedBox(height: 12),

                    // Localisation
                    _buildInfoTile(
                      title: 'Localisation',
                      value: location,
                      icon: Icons.location_on_outlined,
                      isDark: isDark,
                    ),

                    const SizedBox(height: 32),

                    // ✅ BOUTONS D'ACTION
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: onLogout,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.error,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.logout, size: 20),
                                SizedBox(width: 8),
                                Text('Déconnexion'),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: onClose,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: isDark 
                                  ? AppColors.textPrimaryDark 
                                  : AppColors.textPrimary,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              side: BorderSide(
                                color: isDark 
                                    ? AppColors.borderDark 
                                    : AppColors.border,
                                width: 1,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Fermer'),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // ✅ INFO VERSION (comme settings_modal.dart)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark 
                            ? AppColors.backgroundDark 
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'MapDang',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark 
                                      ? AppColors.textPrimaryDark 
                                      : AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Profil utilisateur',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark 
                                      ? AppColors.textHintDark 
                                      : AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                          const Icon(Icons.verified_user, color: AppColors.cyan),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoTile({
    required String title,
    required String value,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.cyan),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
        subtitle: Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}

// Fonction helper pour afficher le modal
void showUserProfilModal(BuildContext context, {
  required String userName,
  required String userRole,
  required String email,
  required String memberSince,
  required String phone,
  required String location,
  required VoidCallback onLogout,
  required VoidCallback onClose,
}) {
  showDialog(
    context: context,
    builder: (context) => UserProfilModal(
      userName: userName,
      userRole: userRole,
      email: email,
      memberSince: memberSince,
      phone: phone,
      location: location,
      onLogout: onLogout,
      onClose: onClose,
    ),
  );
}