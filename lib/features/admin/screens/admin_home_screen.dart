// lib/features/admin/screens/admin_home_screen.dart - VERSION FINALE
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';
import 'package:mapdang_mobile/core/services/api_service.dart';
import 'package:mapdang_mobile/features/admin/screens/add_place_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> 
    with TickerProviderStateMixin {
  late TabController _tabController;
  
  List<Map<String, dynamic>> _pois = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _reports = [];
  String? _authToken;
  bool _isLoading = true;
  
  String _searchQuery = '';
  String? _selectedCategory;

  late AnimationController _animationController;

  final Map<String, bool> _resolvedReports = {};
  
  // ✅ MODE SOMBRE
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    
    _tabController = TabController(length: 3, vsync: this);
    
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _initializeData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeData() async {
    final prefs = await SharedPreferences.getInstance();
    _authToken = prefs.getString('auth_token');
    
    await _loadData();
    setState(() => _isLoading = false);
  }

  Future<void> _loadData() async {
    try {
      final apiService = ApiService();
      final pois = await apiService.getPois();
      final cats = await apiService.getCategories();
      final reports = _authToken != null 
          ? await apiService.getReports(_authToken!)
          : <Map<String, dynamic>>[];
      
      setState(() {
        _pois = List<Map<String, dynamic>>.from(pois);
        _categories = List<Map<String, dynamic>>.from(cats);
        _reports = List<Map<String, dynamic>>.from(reports);
      });
    } catch (e) {
      debugPrint('Erreur chargement données: $e');
    }
  }

  List<Map<String, dynamic>> _getFilteredPois() {
    var pois = _pois;
    
    if (_selectedCategory != null) {
      pois = pois.where((poi) {
        final catName = _getCategoryName(poi['category']);
        return catName == _selectedCategory;
      }).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      pois = pois.where((poi) {
        return poi['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }
    
    return pois;
  }

  String _getCategoryName(dynamic category) {
    if (category is Map && category.containsKey('name')) {
      return category['name'] as String;
    }
    return category.toString();
  }

  Color _getCategoryBackgroundColor(String categoryName) {
    final colorMap = {
      'Administration': const Color(0xFFDDA0DD).withValues(alpha: 0.2),
      'Amphithéâtre': const Color(0xFF90EE90).withValues(alpha: 0.2),
      'Bibliothèque': const Color(0xFFADD8E6).withValues(alpha: 0.2),
      'Restaurant': const Color(0xFFFFD700).withValues(alpha: 0.2),
      'Résidence': const Color(0xFFFFB6C1).withValues(alpha: 0.2),
      'Laboratoire': const Color(0xFFE6E6FA).withValues(alpha: 0.2),
      'Sport': const Color(0xFFFFA07A).withValues(alpha: 0.2),
    };
    
    if (_selectedCategory == categoryName) {
      _animationController.forward();
      Future.delayed(const Duration(milliseconds: 300), () {
        _animationController.reverse();
      });
    }

    return colorMap[categoryName] ?? const Color(0xFFF0F0F0).withValues(alpha: 0.2);
  }

  Future<void> _deletePoi(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce lieu ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color.fromARGB(255, 255, 249, 249)),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm != true || _authToken == null) return;

    try {
      final apiService = ApiService();
      await apiService.deletePoi(id, _authToken!);
      await _loadData();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Lieu supprimé'),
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
    }
  }

  Future<void> _resolveReport(String id) async {
    if (_authToken == null) return;

    try {
      final apiService = ApiService();
      await apiService.resolveReport(id, _authToken!);
      
      setState(() {
        _resolvedReports[id] = true;
      });
      
      await Future.delayed(const Duration(seconds: 1));
      await _loadData();
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Signalement résolu'),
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
    }
  }

  Future<void> _openAddPlaceScreen() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddPlaceScreen(
          categories: _categories,
          authToken: _authToken ?? '',
        ),
      ),
    );

    if (result == true) {
      _loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Lieu ajouté avec succès'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ DÉTECTER SI LE CLAVIER EST VISIBLE
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    
    // ✅ COULEURS SELON LE MODE
    final backgroundColor = _isDarkMode ? const Color(0xFF1C1C1E) : Colors.white;
    final textColor = _isDarkMode ? Colors.white : Colors.black87;
    final cardColor = _isDarkMode ? const Color(0xFF2C2C2E) : Colors.white;
    final borderColor = _isDarkMode ? const Color(0xFF3A3A3C) : Colors.grey.shade200;
    
    if (_isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: const Center(
          child: CircularProgressIndicator(color: Color(0xFF007AFF)),
        ),
      );
    }

    final pendingReports = _reports.where((r) => r['status'] == 'pending').length;
    final resolvedReports = _reports.where((r) => r['status'] == 'resolved').length;
    final resolutionRate = _reports.isNotEmpty 
        ? ((resolvedReports / _reports.length) * 100).round()
        : 0;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // ✅ HEADER AVEC BOUTON MODE SOMBRE À GAUCHE
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: backgroundColor,
                border: Border(
                  bottom: BorderSide(
                    color: borderColor,
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                children: [
                  // ✅ BOUTON MODE SOMBRE À GAUCHE (REMPLACE L'ICÔNE ADMIN)
                  InkWell(
                    onTap: () => setState(() => _isDarkMode = !_isDarkMode),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isDarkMode 
                            ? const Color(0xFF3A3A3C)
                            : const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _isDarkMode 
                              ? const Color(0xFF48484A)
                              : Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        _isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                        color: _isDarkMode ? Colors.amber : const Color(0xFF2C2C2E),
                        size: 22,
                      ),
                    ),
                  ),
                  
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFF007AFF).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Administration',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF007AFF),
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                    ),
                  ),
                  
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Color(0xFF007AFF),
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ],
              ),
            ),

            // ✅ BARRE DE RECHERCHE
            Padding(
              padding: const EdgeInsets.all(16),
              child: TextField(
                onChanged: (value) => setState(() => _searchQuery = value),
                style: TextStyle(
                  fontSize: 15,
                  color: textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Rechercher un lieux...',
                  hintStyle: TextStyle(
                    fontSize: 15,
                    color: _isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: _isDarkMode ? Colors.grey.shade500 : Colors.grey.shade400,
                    size: 22,
                  ),
                  filled: true,
                  fillColor: _isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey.shade50,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: const Color(0xFF007AFF).withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
              ),
            ),

            // STATISTIQUES
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF007AFF).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF007AFF).withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: _buildStatCard(
                        'POIs',
                        _pois.length.toString(),
                        Icons.place_outlined,
                        const Color(0xFF007AFF),
                        textColor,
                      ),
                    ),
                  ),
                  
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFF9500).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFFF9500).withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: _buildStatCard(
                        'En attente',
                        pendingReports.toString(),
                        Icons.warning_amber_outlined,
                        const Color(0xFFFF9500),
                        textColor,
                      ),
                    ),
                  ),
                  
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.only(left: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF34C759).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF34C759).withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: _buildStatCard(
                        'Résolution',
                        '$resolutionRate%',
                        Icons.check_circle_outlined,
                        const Color(0xFF34C759),
                        textColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // FILTRES PAR CATÉGORIE
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  GestureDetector(
                    onTap: () => setState(() => _selectedCategory = null),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: _selectedCategory == null
                            ? Colors.grey.shade200
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: _selectedCategory == null
                              ? Colors.grey.shade400
                              : Colors.grey.shade300,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        'Tous',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: _selectedCategory == null
                              ? Colors.grey.shade800
                              : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  ),
                  
                  ..._getUniqueCategories().map((category) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        decoration: BoxDecoration(
                          color: _selectedCategory == category
                              ? _getCategoryBackgroundColor(category)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _selectedCategory == category
                                ? _getCategoryColor(category)
                                : Colors.grey.shade300,
                            width: _selectedCategory == category ? 2 : 1,
                          ),
                        ),
                        child: _buildFilterChip(
                          category,
                          _selectedCategory == category,
                          () => setState(() => _selectedCategory = category),
                          color: _selectedCategory == category
                              ? _getCategoryColor(category)
                              : Colors.grey.shade700,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // TABS
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: _isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: borderColor,
                ),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: BoxDecoration(
                  color: const Color(0xFF007AFF),
                  borderRadius: BorderRadius.circular(8),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: _isDarkMode ? Colors.grey.shade400 : Colors.grey.shade600,
                labelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.normal,
                ),
                tabs: const [
                  Tab(text: 'POIs'),
                  Tab(text: 'Signalements'),
                  Tab(text: 'Catégories'),
                ],
              ),
            ),

            const SizedBox(height: 8),

            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildPoisTab(textColor, cardColor, borderColor),
                  _buildReportsTab(textColor),
                  _buildCategoriesTab(textColor, cardColor, borderColor),
                ],
              ),
            ),
          ],
        ),
      ),
      
      // ✅ BOUTON + (MASQUÉ QUAND CLAVIER VISIBLE)
      floatingActionButton: keyboardVisible ? null : FloatingActionButton(
        onPressed: _openAddPlaceScreen,
        backgroundColor: const Color(0xFF007AFF),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add,
          color: Colors.white,
          size: 28,
        ),
      ),
    );
  }

  Color _getCategoryColor(String categoryName) {
    final colorMap = {
      'Administration': const Color(0xFFDDA0DD),
      'Amphithéâtre': const Color(0xFF90EE90),
      'Bibliothèque': const Color(0xFFADD8E6),
      'Restaurant': const Color(0xFFFFD700),
      'Résidence': const Color(0xFFFFB6C1),
      'Laboratoire': const Color(0xFFE6E6FA),
      'Sport': const Color(0xFFFFA07A),
    };
    return colorMap[categoryName] ?? const Color(0xFF007AFF);
  }

  List<String> _getUniqueCategories() {
    return _pois
        .map((p) => _getCategoryName(p['category']))
        .toSet()
        .toList()
        ..sort();
  }

  Widget _buildStatCard(
    String label,
    String value,
    IconData icon,
    Color color,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: color,
            size: 20,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPoisTab(Color textColor, Color cardColor, Color borderColor) {
    final filteredPois = _getFilteredPois();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Mes POIs',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Text(
                '${filteredPois.length} lieu${filteredPois.length > 1 ? 'x' : ''}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredPois.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aucun POI trouvé',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredPois.length,
                  itemBuilder: (context, index) {
                    final poi = filteredPois[index];
                    return AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        final categoryName = _getCategoryName(poi['category']);
                        final isSelected = _selectedCategory == categoryName;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _getCategoryBackgroundColor(categoryName)
                                : cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? _getCategoryColor(categoryName).withValues(alpha: 0.3)
                                  : borderColor,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: _buildPoiCard(filteredPois[index], textColor),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildPoiCard(Map<String, dynamic> poi, Color textColor) {
    final categoryName = _getCategoryName(poi['category']);
    final imageUrl = poi['image'] ?? 'https://picsum.photos/400/200?random=${poi['id']}';

    return Row(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(12),
          ),
          child: Image.network(
            imageUrl,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => Container(
              width: 70,
              height: 70,
              color: Colors.grey.shade100,
              child: Icon(
                Icons.place_outlined,
                size: 28,
                color: Colors.grey.shade400,
              ),
            ),
          ),
        ),
        
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        poi['name'],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showPoiOptions(poi),
                      icon: Icon(
                        Icons.more_vert,
                        size: 20,
                        color: Colors.grey.shade500,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(
                        minWidth: 24,
                        minHeight: 24,
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 4),
                
                Text(
                  poi['description'] ?? 'Pas de description',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: 6),
                
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getCategoryColor(categoryName).withValues(alpha:0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    categoryName,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: _getCategoryColor(categoryName),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  void _showPoiOptions(Map<String, dynamic> poi) {
    showModalBottomSheet(
      context: context,
      backgroundColor: _isDarkMode ? const Color(0xFF2C2C2E) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            
            ListTile(
              leading: Icon(
                Icons.edit_outlined,
                color: _isDarkMode ? Colors.white : Colors.grey.shade700,
                size: 22,
              ),
              title: Text(
                'Modifier',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: _isDarkMode ? Colors.white : Colors.black87,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            
            ListTile(
              leading: Icon(
                Icons.delete_outline,
                color: Colors.red.shade500,
                size: 22,
              ),
              title: Text(
                'Supprimer',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: Colors.red.shade500,
                ),
              ),
              onTap: () {
                Navigator.pop(context);
                _deletePoi(poi['id'].toString());
              },
            ),
            
            const SizedBox(height: 8),
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Container(
                width: double.infinity,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Annuler',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ),
            ),
            
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }

  Widget _buildReportsTab(Color textColor) {
    final pendingReports = _reports.where((r) => r['status'] == 'pending').toList();
    final resolvedReports = _reports.where((r) => r['status'] == 'resolved').toList();

    return SingleChildScrollView(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Signalements',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
                Text(
                  '${pendingReports.length} en attente',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: pendingReports.isEmpty 
                        ? Colors.grey.shade500 
                        : Colors.orange.shade600,
                  ),
                ),
              ],
            ),
          ),

          if (pendingReports.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Signalements en attente',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...pendingReports.map((report) => _buildPendingReportCard(report, textColor)),
                ],
              ),
            ),

          if (resolvedReports.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Signalements résolus',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...resolvedReports.map((report) => _buildResolvedReportCard(report, textColor)),
                ],
              ),
            ),

          if (pendingReports.isEmpty && resolvedReports.isEmpty)
            SizedBox(
              height: 300,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun signalement',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildPendingReportCard(Map<String, dynamic> report, Color textColor) {
    final reportId = report['id'].toString();
    final isResolving = _resolvedReports.containsKey(reportId);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  children: [
                    Icon(
                      isResolving ? Icons.check_circle : Icons.warning_amber_outlined,
                      color: isResolving
                          ? const Color(0xFF34C759)
                          : Colors.grey.shade700,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        report['poiName'] ?? 'Lieu inconnu',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isResolving)
                ElevatedButton(
                  onPressed: () => _resolveReport(reportId),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: const Size(80, 32),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Résoudre',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              if (isResolving)
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Color(0xFF34C759),
                    ),
                  ),
                ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isDarkMode ? const Color(0xFF3A3A3C) : Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Message:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  report['message'] ?? 'Pas de message',
                  style: TextStyle(
                    fontSize: 13,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey.shade500,
              ),
              const SizedBox(width: 6),
              Text(
                report['date'] ?? 'Date inconnue',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const Spacer(),
              if (isResolving)
                const Text(
                  'En cours de résolution...',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF34C759),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResolvedReportCard(Map<String, dynamic> report, Color textColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isDarkMode ? const Color(0xFF2C2C2E) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF34C759),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        report['poiName'] ?? 'Lieu inconnu',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF34C759),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'RÉSOLU',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _isDarkMode ? const Color(0xFF3A3A3C) : Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Message résolu:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  report['message'] ?? 'Pas de message',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 12),
          
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: Colors.grey.shade400,
              ),
              const SizedBox(width: 6),
              Text(
                'Résolu le: ${report['resolvedDate'] ?? report['date'] ?? 'Date inconnue'}',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoriesTab(Color textColor, Color cardColor, Color borderColor) {
    final uniqueCategories = _getUniqueCategories();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Catégories',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
              ),
              Text(
                '${uniqueCategories.length} catégorie${uniqueCategories.length > 1 ? 's' : ''}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey.shade500,
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: uniqueCategories.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.category_outlined,
                        size: 48,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Aucune catégorie',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: uniqueCategories.length,
                  itemBuilder: (context, index) {
                    final category = uniqueCategories[index];
                    final poisCount = _pois.where((poi) => 
                      _getCategoryName(poi['category']) == category
                    ).length;
                    
                    return AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        final isSelected = _selectedCategory == category;
                        
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? _getCategoryBackgroundColor(category)
                                : cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? _getCategoryColor(category).withValues(alpha:0.3)
                                  : borderColor,
                              width: isSelected ? 2 : 1,
                            ),
                          ),
                          child: child,
                        );
                      },
                      child: _buildCategoryCard(category, poisCount, textColor),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(String category, int poisCount, Color textColor) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _getCategoryColor(category).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.category_outlined,
              color: _getCategoryColor(category),
              size: 20,
            ),
          ),
          
          const SizedBox(width: 12),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$poisCount lieu${poisCount > 1 ? 'x' : ''}',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          
          Icon(
            Icons.chevron_right,
            color: Colors.grey.shade400,
            size: 20,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, {Color? color}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: color ?? (isSelected ? Colors.white : Colors.grey.shade700),
          ),
        ),
      ),
    );
  }
}