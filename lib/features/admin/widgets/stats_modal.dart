// lib/features/admin/widgets/stats_modal.dart - MODAL STATISTIQUES ✅
import 'package:flutter/material.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';

class StatsModal extends StatelessWidget {
  final int totalPois;
  final int totalReports;
  final int pendingReports;
  final int resolvedReports;
  final Map<String, int> poisByCategory;

  const StatsModal({
    super.key,
    required this.totalPois,
    required this.totalReports,
    required this.pendingReports,
    required this.resolvedReports,
    required this.poisByCategory,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final resolutionRate = totalReports > 0 
        ? ((resolvedReports / totalReports) * 100).round() 
        : 0;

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
            // ✅ HEADER AVEC GRADIENT CYAN/TEAL
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                gradient: AppColors.gradientOcean, // Cyan → Teal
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
                      Icons.bar_chart,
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
                          'Statistiques',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Vue d\'ensemble du campus',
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
                    // ✅ 4 GRANDES CARDS STATISTIQUES
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'POIs',
                            totalPois.toString(),
                            Icons.place,
                            AppColors.blue,
                            isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            'Signalements',
                            totalReports.toString(),
                            Icons.flag,
                            AppColors.orange,
                            isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatCard(
                            'En attente',
                            pendingReports.toString(),
                            Icons.pending,
                            AppColors.warning,
                            isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildStatCard(
                            'Résolution',
                            '$resolutionRate%',
                            Icons.check_circle,
                            AppColors.success,
                            isDark,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // ✅ GRAPHIQUE PAR CATÉGORIE
                    Text(
                      'POIs par catégorie',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 16),
                    ...poisByCategory.entries.map((entry) {
                      final percentage = totalPois > 0 
                          ? (entry.value / totalPois * 100).round() 
                          : 0;
                      return _buildCategoryBar(
                        entry.key,
                        entry.value,
                        percentage,
                        isDark,
                      );
                    }),

                    const SizedBox(height: 32),

                    // ✅ SECTION INSIGHTS
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.cyan.withValues(alpha: 0.1),
                            AppColors.blue.withValues(alpha: 0.1),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.cyan.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lightbulb,
                                color: AppColors.cyan,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Insights',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark 
                                      ? AppColors.textPrimaryDark 
                                      : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildInsight(
                            pendingReports == 0
                                ? '✅ Aucun signalement en attente'
                                : '⚠️ $pendingReports signalement(s) à traiter',
                            isDark,
                          ),
                          const SizedBox(height: 8),
                          _buildInsight(
                            'Taux de résolution: $resolutionRate%',
                            isDark,
                          ),
                          const SizedBox(height: 8),
                          _buildInsight(
                            'Total de $totalPois lieux référencés',
                            isDark,
                          ),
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

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBar(
    String category,
    int count,
    int percentage,
    bool isDark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                category,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark 
                      ? AppColors.textPrimaryDark 
                      : AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.cyan.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.cyan,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: isDark 
                  ? AppColors.borderDark 
                  : AppColors.border,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.cyan),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsight(String text, bool isDark) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('• ', style: TextStyle(fontSize: 16)),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              color: isDark 
                  ? AppColors.textSecondaryDark 
                  : AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}