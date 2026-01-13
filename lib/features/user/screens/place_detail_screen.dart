// lib/features/user/screens/place_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';
import 'package:mapdang_mobile/core/constants/app_constants.dart';
import 'package:mapdang_mobile/core/services/api_service.dart';
import 'package:share_plus/share_plus.dart';

class PlaceDetailScreen extends StatefulWidget {
  final Map<String, dynamic> poi;
  final String? userRole;
  final String? authToken;
  final VoidCallback? onNavigate;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  const PlaceDetailScreen({
    super.key,
    required this.poi,
    this.userRole,
    this.authToken,
    this.onNavigate,
    this.onEdit,
    this.onDelete,
  });

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  List<Map<String, dynamic>> _courses = [];
  bool _isLoadingCourses = false;
  bool _showCourseForm = false;
  bool _showReportModal = false;
  final _courseFormKey = GlobalKey<FormState>();
  
  // Form controllers
  final _courseNameController = TextEditingController();
  final _courseCodeController = TextEditingController();
  final _professorController = TextEditingController();
  final _roomController = TextEditingController();
  final _startTimeController = TextEditingController();
  final _endTimeController = TextEditingController();
  String _selectedDay = 'Lundi';
  
  final _reportMessageController = TextEditingController();
  bool _isSendingReport = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  @override
  void dispose() {
    _courseNameController.dispose();
    _courseCodeController.dispose();
    _professorController.dispose();
    _roomController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _reportMessageController.dispose();
    super.dispose();
  }

  void _loadCourses() {
    if (widget.poi['courses'] != null) {
      setState(() {
        _courses = List<Map<String, dynamic>>.from(widget.poi['courses']);
      });
    }
  }

  Future<void> _addCourse() async {
    if (!_courseFormKey.currentState!.validate()) return;

    setState(() => _isLoadingCourses = true);

    try {
      final courseData = {
        'name': _courseNameController.text,
        'code': _courseCodeController.text,
        'professor': _professorController.text,
        'room': _roomController.text.isEmpty ? widget.poi['name'] : _roomController.text,
        'startTime': _startTimeController.text,
        'endTime': _endTimeController.text,
        'day': _selectedDay,
      };

      final apiService = ApiService();
      final newCourse = await apiService.addCourse(
        widget.poi['id'],
        courseData,
        widget.authToken!,
      );

      setState(() {
        _courses.add(newCourse);
        _showCourseForm = false;
        _clearCourseForm();
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Cours ajouté avec succès'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingCourses = false);
      }
    }
  }

  void _clearCourseForm() {
    _courseNameController.clear();
    _courseCodeController.clear();
    _professorController.clear();
    _roomController.clear();
    _startTimeController.clear();
    _endTimeController.clear();
    _selectedDay = 'Lundi';
  }

  Future<void> _sendReport() async {
    if (_reportMessageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez entrer un message'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isSendingReport = true);

    try {
      final apiService = ApiService();
      await apiService.sendReport(
        widget.poi['id'],
        widget.poi['name'],
        _reportMessageController.text,
        widget.authToken,
      );

      if (!mounted) return;
      setState(() {
        _showReportModal = false;
        _reportMessageController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Signalement envoyé'),
          backgroundColor: AppColors.success,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSendingReport = false);
      }
    }
  }

  String _getCategoryName(dynamic category) {
    if (category is Map && category.containsKey('name')) {
      return category['name'] as String;
    }
    return category.toString();
  }

  Color _getCategoryColor(String categoryName) {
    const categoryColors = {
      'Amphithéâtre': AppColors.blue,
      'Restaurant': AppColors.orange,
      'Administration': AppColors.error,
      'Résidence': AppColors.success,
      'Bibliothèque': Color(0xFF8B5CF6),
      'Laboratoire': AppColors.cyan,
    };
    return categoryColors[categoryName] ?? AppColors.textSecondary;
  }

  bool _isAcademicPlace() {
    final categoryName = _getCategoryName(widget.poi['category']);
    return categoryName == 'Amphithéâtre' || categoryName == 'Laboratoire';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final categoryName = _getCategoryName(widget.poi['category']);
    final categoryColor = _getCategoryColor(categoryName);
    final imageUrl = widget.poi['image'] ?? 'https://picsum.photos/400/200?random=${widget.poi['id']}';

    return Scaffold(
      body: Stack(
        children: [
          // Content
          CustomScrollView(
            slivers: [
              // Image Header
              SliverAppBar(
                expandedHeight: 250,
                pinned: true,
                backgroundColor: isDark ? AppColors.surfaceDark : Colors.white,
                leading: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha:0.3),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: isDark ? AppColors.surfaceDark : AppColors.surface,
                          child: const Icon(Icons.place, size: 80),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.7),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: categoryColor,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: AppColors.shadowMd,
                              ),
                              child: Text(
                                categoryName,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.poi['name'],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    color: Colors.black,
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Action Buttons
                      _buildActionButtons(isDark),

                      const SizedBox(height: 24),

                      // Description
                      Text(
                        'Description',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.poi['description'] ?? 'Aucune description disponible',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),

                      // Courses Section (if academic)
                      if (_isAcademicPlace() || widget.userRole == 'admin') ...[
                        const SizedBox(height: 32),
                        _buildCoursesSection(isDark),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),

          // Course Form Modal
          if (_showCourseForm) _buildCourseFormModal(isDark),

          // Report Modal
          if (_showReportModal) _buildReportModal(isDark),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: Container(
            decoration: BoxDecoration(
              gradient: AppColors.gradientPrimary,
              borderRadius: BorderRadius.circular(12),
              boxShadow: AppColors.shadowGlow,
            ),
            child: ElevatedButton.icon(
              onPressed: widget.onNavigate,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              icon: const Icon(Icons.navigation, color: Colors.white),
              label: const Text(
                'Y aller',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _buildIconButton(
          Icons.share,
          () {
            Share.share('${widget.poi['name']} - MapDang');
          },
          isDark,
        ),
        if (widget.userRole == 'admin') ...[
          const SizedBox(width: 8),
          _buildIconButton(Icons.edit, widget.onEdit, isDark),
        ] else ...[
          const SizedBox(width: 8),
          _buildIconButton(
            Icons.flag,
            () => setState(() => _showReportModal = true),
            isDark,
            color: AppColors.warning,
          ),
        ],
      ],
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback? onPressed, bool isDark, {Color? color}) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
      ),
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: color ?? (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary)),
      ),
    );
  }

  Widget _buildCoursesSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today, size: 20, color: AppColors.primary),
                const SizedBox(width: 8),
                Text(
                  'Planning des cours',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
              ],
            ),
            if (widget.userRole == 'admin')
              TextButton.icon(
                onPressed: () => setState(() => _showCourseForm = true),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
                style: TextButton.styleFrom(foregroundColor: AppColors.primary),
              ),
          ],
        ),
        const SizedBox(height: 12),
        _courses.isEmpty
            ? Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.surfaceDark : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.borderDark : AppColors.border,
                    style: BorderStyle.solid,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Column(
                    children: [
                      Icon(
                        Icons.event_busy,
                        size: 48,
                        color: isDark ? AppColors.textHintDark : AppColors.textHint,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aucun cours planifié',
                        style: TextStyle(
                          color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _courses.length,
                itemBuilder: (context, index) {
                  final course = _courses[index];
                  return _buildCourseCard(course, isDark);
                },
              ),
      ],
    );
  }

  Widget _buildCourseCard(Map<String, dynamic> course, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.borderDark : AppColors.border,
        ),
        boxShadow: AppColors.shadowSm,
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 50,
              padding: const EdgeInsets.symmetric(vertical: 8),
              decoration: BoxDecoration(
                color: isDark ? AppColors.backgroundDark : AppColors.surface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                children: [
                  Text(
                    course['day'].toString().substring(0, 3),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    '${course['startTime'].toString().split(':')[0]}h',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    course['name'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Pr. ${course['professor']} • ${course['code']}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (course['room'] != null) ...[
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.room, size: 12, color: AppColors.textHint),
                        const SizedBox(width: 4),
                        Text(
                          course['room'],
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? AppColors.textHintDark : AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourseFormModal(bool isDark) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 500),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _courseFormKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Ajouter un cours', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 20),
                  
                  // Nom du cours
                  TextFormField(
                    controller: _courseNameController,
                    decoration: const InputDecoration(labelText: 'Nom du cours'),
                    validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  
                  // Code et Professeur
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _courseCodeController,
                          decoration: const InputDecoration(labelText: 'Code'),
                          validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: TextFormField(
                          controller: _professorController,
                          decoration: const InputDecoration(labelText: 'Professeur'),
                          validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Salle
                  TextFormField(
                    controller: _roomController,
                    decoration: InputDecoration(
                      labelText: 'Salle',
                      hintText: 'Par défaut: ${widget.poi['name']}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Horaires
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _startTimeController,
                          decoration: const InputDecoration(labelText: 'Début (HH:MM)'),
                          validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _endTimeController,
                          decoration: const InputDecoration(labelText: 'Fin (HH:MM)'),
                          validator: (v) => v?.isEmpty ?? true ? 'Requis' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // Jour
                  DropdownButtonFormField<String>(
                    initialValue: _selectedDay,
                    decoration: const InputDecoration(labelText: 'Jour'),
                    items: AppConstants.daysOfWeek.map((day) {
                      return DropdownMenuItem(value: day, child: Text(day));
                    }).toList(),
                    onChanged: (v) => setState(() => _selectedDay = v!),
                  ),
                  
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => setState(() => _showCourseForm = false),
                          child: const Text('Annuler'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _isLoadingCourses ? null : _addCourse,
                          child: _isLoadingCourses
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Text('Ajouter'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReportModal(bool isDark) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(20),
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: isDark ? AppColors.surfaceDark : Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.flag, size: 48, color: AppColors.warning),
              const SizedBox(height: 16),
              Text(
                'Signaler un problème',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Décrivez le problème (horaires, emplacement, etc.)',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _reportMessageController,
                maxLines: 4,
                maxLength: 500,
                decoration: const InputDecoration(
                  hintText: 'Votre message...',
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _showReportModal = false;
                          _reportMessageController.clear();
                        });
                      },
                      child: const Text('Annuler'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSendingReport ? null : _sendReport,
                      child: _isSendingReport
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Envoyer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}