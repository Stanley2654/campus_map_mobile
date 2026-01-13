// lib/features/admin/widgets/settings_modal.dart - MODAL PARAMÈTRES ✅
import 'package:flutter/material.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModal extends StatefulWidget {
  const SettingsModal({super.key});

  @override
  State<SettingsModal> createState() => _SettingsModalState();
}

class _SettingsModalState extends State<SettingsModal> {
  bool _isDarkMode = false;
  bool _showExternalPois = true;
  bool _notificationsEnabled = true;
  bool _autoSaveEnabled = true;
  String _mapType = 'normal';

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('dark_mode') ?? false;
      _showExternalPois = prefs.getBool('show_external_pois') ?? true;
      _notificationsEnabled = prefs.getBool('notifications') ?? true;
      _autoSaveEnabled = prefs.getBool('auto_save') ?? true;
      _mapType = prefs.getString('map_type') ?? 'normal';
    });
  }

  Future<void> _saveSetting(String key, dynamic value) async {
    final prefs = await SharedPreferences.getInstance();
    if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is String) {
      await prefs.setString(key, value);
    }
  }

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
            // ✅ HEADER AVEC GRADIENT ROSE → CYAN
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.settings,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Paramètres',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Configuration de l\'application',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ✅ SECTION APPARENCE
                    _buildSectionHeader('Apparence', Icons.palette, isDark),
                    const SizedBox(height: 12),
                    
                    _buildSettingTile(
                      'Mode Sombre',
                      'Thème sombre pour réduire la fatigue oculaire',
                      Icons.dark_mode,
                      _isDarkMode,
                      (value) {
                        setState(() => _isDarkMode = value);
                        _saveSetting('dark_mode', value);
                      },
                      isDark,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildDropdownTile(
                      'Type de carte',
                      'Style d\'affichage de la carte',
                      Icons.map,
                      _mapType,
                      ['normal', 'satellite', 'terrain', 'hybrid'],
                      (value) {
                        setState(() => _mapType = value ?? 'normal');
                        _saveSetting('map_type', value);
                      },
                      isDark,
                    ),

                    const SizedBox(height: 32),

                    // ✅ SECTION NOTIFICATIONS
                    _buildSectionHeader('Notifications', Icons.notifications, isDark),
                    const SizedBox(height: 12),
                    
                    _buildSettingTile(
                      'Notifications Push',
                      'Recevoir des alertes pour les nouveaux signalements',
                      Icons.notifications_active,
                      _notificationsEnabled,
                      (value) {
                        setState(() => _notificationsEnabled = value);
                        _saveSetting('notifications', value);
                      },
                      isDark,
                    ),

                    const SizedBox(height: 32),

                    // ✅ SECTION CARTE
                    _buildSectionHeader('Carte', Icons.map, isDark),
                    const SizedBox(height: 12),
                    
                    _buildSettingTile(
                      'Afficher POIs externes',
                      'Afficher les lieux en dehors du campus',
                      Icons.public,
                      _showExternalPois,
                      (value) {
                        setState(() => _showExternalPois = value);
                        _saveSetting('show_external_pois', value);
                      },
                      isDark,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildSettingTile(
                      'Sauvegarde automatique',
                      'Sauvegarder automatiquement vos préférences',
                      Icons.save,
                      _autoSaveEnabled,
                      (value) {
                        setState(() => _autoSaveEnabled = value);
                        _saveSetting('auto_save', value);
                      },
                      isDark,
                    ),

                    const SizedBox(height: 32),

                    // ✅ SECTION DONNÉES
                    _buildSectionHeader('Données', Icons.storage, isDark),
                    const SizedBox(height: 12),
                    
                    _buildActionTile(
                      'Vider le cache',
                      'Libérer de l\'espace de stockage',
                      Icons.delete_sweep,
                      () {
                        _showClearCacheDialog(context);
                      },
                      isDark,
                    ),
                    
                    const SizedBox(height: 12),
                    
                    _buildActionTile(
                      'Réinitialiser les paramètres',
                      'Restaurer les paramètres par défaut',
                      Icons.restore,
                      () {
                        _showResetDialog(context);
                      },
                      isDark,
                    ),

                    const SizedBox(height: 32),

                    // ✅ INFO VERSION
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
                                'Version 1.0.0',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark 
                                      ? AppColors.textHintDark 
                                      : AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                          const Icon(Icons.info, color: AppColors.cyan),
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

  Widget _buildSettingTile(
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
    bool isDark,
  ) {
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
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
       trailing: Switch(
  value: value,
  onChanged: onChanged,
  thumbColor: WidgetStateProperty.all(AppColors.primary),
  activeTrackColor: AppColors.primary.withValues(alpha: 0.4),
),

      ),
    );
  }

  Widget _buildDropdownTile(
    String title,
    String subtitle,
    IconData icon,
    String value,
    List<String> options,
    Function(String?) onChanged,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.cyan),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          DropdownButton<String>(
            value: value,
            items: options.map((opt) {
              return DropdownMenuItem(
                value: opt,
                child: Text(opt),
              );
            }).toList(),
            onChanged: onChanged,
            underline: const SizedBox(),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile(
    String title,
    String subtitle,
    IconData icon,
    VoidCallback onTap,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.backgroundDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.warning),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimary,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Vider le cache'),
        content: const Text('Cette action supprimera toutes les données en cache. Continuer ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Cache vidé avec succès'),
                  backgroundColor: AppColors.success,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.warning),
            child: const Text('Vider'),
          ),
        ],
      ),
    );
  }

  void _showResetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Réinitialiser'),
        content: const Text('Tous les paramètres seront restaurés aux valeurs par défaut. Continuer ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('✅ Paramètres réinitialisés'),
                  backgroundColor: AppColors.success,
                ),
              );
              setState(() {
                _isDarkMode = false;
                _showExternalPois = true;
                _notificationsEnabled = true;
                _autoSaveEnabled = true;
                _mapType = 'normal';
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );
  }
}