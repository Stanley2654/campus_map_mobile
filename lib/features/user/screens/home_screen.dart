// lib/features/user/screens/home_screen.dart - ✅ VERSION CAMPUS CORRIGÉE
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';
import 'package:mapdang_mobile/core/constants/app_constants.dart';
import 'package:mapdang_mobile/core/services/api_service.dart';
import 'package:mapdang_mobile/core/services/location_service.dart';
import 'package:mapdang_mobile/features/admin/widgets/user_profil_modal.dart';
import 'package:mapdang_mobile/features/user/screens/place_detail_screen.dart';
import 'package:mapdang_mobile/features/admin/screens/add_place_screen.dart';
import 'package:mapdang_mobile/features/admin/widgets/stats_modal.dart';
import 'package:mapdang_mobile/features/admin/widgets/settings_modal.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};
  final Set<Polyline> _polylines = {};
  Position? _currentPosition;
  bool _isLoading = true;
  bool _isLocating = false;
  bool _isNavigating = false;
  bool _isDarkMode = false;
  
  bool _showOnlyMyPois = false;
  
  String _searchQuery = '';
  final List<String> _activeFilters = [];
  MapType _mapType = MapType.normal;
  
  List<Map<String, dynamic>> _allPois = [];
  List<Map<String, dynamic>> _categories = [];
  List<Map<String, dynamic>> _reports = [];
  Map<String, dynamic>? _selectedPoi;
  String? _authToken;
  String _userRole = 'student';
  
  bool _isSidebarOpen = false;

  @override
  void initState() {
    super.initState();
    
    // ✅ RENDRE LA BARRE SYSTÈME TRANSPARENTE
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await _loadUserData();
    await _loadMapData();
    await _requestLocationPermission();
    setState(() => _isLoading = false);
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _authToken = prefs.getString(AppConstants.keyAuthToken);
      _userRole = prefs.getString(AppConstants.keyUserRole) ?? 'admin';
      _isDarkMode = prefs.getBool(AppConstants.keyDarkMode) ?? false;
    });
  }

  Future<void> _loadMapData() async {
    try {
      final apiService = ApiService();
      final pois = await apiService.getPois();
      final cats = await apiService.getCategories();
      
      if (_userRole == 'admin' && _authToken != null) {
        final reports = await apiService.getReports(_authToken!);
        setState(() {
          _reports = List<Map<String, dynamic>>.from(reports);
        });
      }
      
      setState(() {
        _allPois = List<Map<String, dynamic>>.from(pois);
        _categories = List<Map<String, dynamic>>.from(cats);
      });
      
      _updateMarkers();
    } catch (e) {
      debugPrint('Erreur chargement données: $e');
    }
  }

  Future<void> _requestLocationPermission() async {
    try {
      final locationService = LocationService();
      final position = await locationService.getCurrentPosition();
      if (position != null) {
        setState(() => _currentPosition = position);
      }
    } catch (e) {
      debugPrint('Erreur localisation: $e');
    }
  }

  void _updateMarkers() {
    _markers.clear();
    
    final filteredPois = _getFilteredPois();
    
    for (var poi in filteredPois) {
      final categoryName = _getCategoryName(poi['category']);
      final categoryColor = _getCategoryColor(categoryName);
      
      _markers.add(
        Marker(
          markerId: MarkerId(poi['id'].toString()),
          position: LatLng(poi['lat'], poi['lng']),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            _getHueFromColor(categoryColor),
          ),
          infoWindow: InfoWindow(
            title: poi['name'],
            snippet: poi['description'],
          ),
          onTap: () => _onMarkerTap(poi),
        ),
      );
    }
    
    setState(() {});
  }

  List<Map<String, dynamic>> _getFilteredPois() {
    var pois = _allPois;
    
    if (_activeFilters.isNotEmpty) {
      pois = pois.where((poi) {
        final categoryName = _getCategoryName(poi['category']);
        return _activeFilters.contains(categoryName);
      }).toList();
    }
    
    if (_searchQuery.isNotEmpty) {
      pois = pois.where((poi) {
        final name = poi['name'].toString().toLowerCase();
        final category = _getCategoryName(poi['category']).toLowerCase();
        final query = _searchQuery.toLowerCase();
        return name.contains(query) || category.contains(query);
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

  Color _getCategoryColor(String categoryName) {
    final colorMap = {
      'Amphithéâtre': AppColors.blue,
      'Restaurant': AppColors.orange,
      'Administration': AppColors.error,
      'Résidence': AppColors.success,
      'Bibliothèque': const Color(0xFF8B5CF6),
      'Laboratoire': AppColors.cyan,
      'Sport': AppColors.amber,
    };
    return colorMap[categoryName] ?? AppColors.textSecondary;
  }

  double _getHueFromColor(Color color) {
    if (color == AppColors.blue) return BitmapDescriptor.hueBlue;
    if (color == AppColors.orange) return BitmapDescriptor.hueOrange;
    if (color == AppColors.error) return BitmapDescriptor.hueRed;
    if (color == AppColors.success) return BitmapDescriptor.hueGreen;
    if (color == AppColors.cyan) return BitmapDescriptor.hueCyan;
    if (color == AppColors.amber) return BitmapDescriptor.hueYellow;
    return BitmapDescriptor.hueViolet;
  }

  void _onMarkerTap(Map<String, dynamic> poi) {
    setState(() => _selectedPoi = poi);
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(poi['lat'], poi['lng']),
        AppConstants.selectedPoiZoom,
      ),
    );
  }

  Future<void> _handleNavigation() async {
    if (_selectedPoi == null || _currentPosition == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Position requise pour la navigation'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_isNavigating) {
      setState(() {
        _isNavigating = false;
        _polylines.clear();
      });
      return;
    }

    setState(() => _isNavigating = true);

    try {
      final apiService = ApiService();
      final result = await apiService.getItinerary(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        _selectedPoi!['lat'],
        _selectedPoi!['lng'],
      );

      final path = (result['path'] as List).map((p) => 
        LatLng(p[0] as double, p[1] as double)
      ).toList();

      setState(() {
        _polylines.clear();
        _polylines.add(
          Polyline(
            polylineId: const PolylineId('route'),
            points: path,
            color: AppColors.primary,
            width: 6,
            patterns: [PatternItem.dash(20), PatternItem.gap(10)],
          ),
        );
      });

      _fitBounds(path);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur: ${e.toString()}'),
          backgroundColor: AppColors.error,
        ),
      );
      setState(() => _isNavigating = false);
    }
  }

  void _fitBounds(List<LatLng> points) {
    if (points.isEmpty || _mapController == null) return;

    double minLat = points[0].latitude;
    double maxLat = points[0].latitude;
    double minLng = points[0].longitude;
    double maxLng = points[0].longitude;

    for (var point in points) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    _mapController!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        50,
      ),
    );
  }

  Future<void> _goToMyLocation() async {
    setState(() => _isLocating = true);

    try {
      final locationService = LocationService();
      final position = await locationService.getCurrentPosition();
      
      if (position != null) {
        setState(() => _currentPosition = position);
        _mapController?.animateCamera(
          CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude),
            AppConstants.navigationZoom,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur de localisation'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLocating = false);
      }
    }
  }

  Future<void> _toggleDarkMode() async {
    setState(() => _isDarkMode = !_isDarkMode);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyDarkMode, _isDarkMode);
    
    if (_mapController != null) {
      _mapController!.setMapStyle(_isDarkMode ? _darkMapStyle : null);
    }
  }

  void _showStatsModal() {
    final poisByCategory = <String, int>{};
    for (var poi in _allPois) {
      final cat = _getCategoryName(poi['category']);
      poisByCategory[cat] = (poisByCategory[cat] ?? 0) + 1;
    }

    showDialog(
      context: context,
      builder: (context) => StatsModal(
        totalPois: _allPois.length,
        totalReports: _reports.length,
        pendingReports: _reports.where((r) => r['status'] == 'pending').length,
        resolvedReports: _reports.where((r) => r['status'] == 'resolved').length,
        poisByCategory: poisByCategory,
      ),
    );
  }

  void _showSettingsModal() {
    showDialog(
      context: context,
      // ignore: prefer_const_constructors
      builder: (context) => SettingsModal(),
    );
  }

  Future<void> _showUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Récupérer les informations de l'utilisateur
    final userName = prefs.getString('user_name') ?? 'Utilisateur MapDang';
    final userEmail = prefs.getString('user_email') ?? 'user@mapdang.local';
    final userPhone = prefs.getString('user_phone') ?? '+237 XXX XXX XXX';
    final memberSince = prefs.getString('member_since') ?? '27/12/2025';
    final userLocation = prefs.getString('user_location') ?? 'Ngaoundéré, Cameroun';
    
    if (!mounted) return;
    
    showUserProfilModal(
      context,
      userName: userName,
      userRole: _userRole.toUpperCase(),
      email: userEmail,
      memberSince: memberSince,
      phone: userPhone,
      location: userLocation,
      onLogout: () async {
        Navigator.of(context).pop();
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/onboarding');
      },
      onClose: () => Navigator.of(context).pop(),
    );
  }

  void _toggleLayersVisibility() {
    setState(() {
      _showOnlyMyPois = !_showOnlyMyPois;
    });

    if (_mapController != null) {
      if (_showOnlyMyPois) {
        _mapController!.setMapStyle(_minimalMapStyle);
      } else {
        _mapController!.setMapStyle(_isDarkMode ? _darkMapStyle : null);
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _showOnlyMyPois 
              ? '👁️ Affichage: Mes lieux uniquement' 
              : '🗺️ Affichage: Tous les lieux',
        ),
        backgroundColor: AppColors.cyan,
        duration: const Duration(seconds: 2),
      ),
    );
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
      _loadMapData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Lieu ajouté avec succès'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  void _toggleFilter(String category) {
    setState(() {
      if (_activeFilters.contains(category)) {
        _activeFilters.remove(category);
      } else {
        _activeFilters.add(category);
      }
      _updateMarkers();
    });
  }

  List<String> _getUniqueCategoryNames() {
    final names = <String>{};
    for (var poi in _allPois) {
      names.add(_getCategoryName(poi['category']));
    }
    return names.toList()..sort();
  }

  int get _pendingReportsCount => _reports.where((r) => r['status'] == 'pending').length;

  @override
  Widget build(BuildContext context) {
    // ✅ DÉTECTER SI LE CLAVIER EST VISIBLE
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;
    final isDark = _isDarkMode;

    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 16),
              Text(
                'Chargement de MapDang...',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          // ✅ MAP CENTRÉE SUR LES COORDONNÉES EXACTES
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: LatLng(7.418812, 13.540098), // ✅ COORDONNÉES EXACTES
              zoom: 16.0,
            ),
            markers: _markers,
            polylines: _polylines,
            onMapCreated: (controller) {
              _mapController = controller;
              if (_isDarkMode) {
                controller.setMapStyle(_darkMapStyle);
              }
            },
            onTap: (_) => setState(() => _selectedPoi = null),
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapType: _mapType,
          ),

          // ✅ BARRE DE RECHERCHE SIMPLIFIÉE
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // BOUTON HAMBURGER
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: IconButton(
                        onPressed: () => setState(() => _isSidebarOpen = true),
                        icon: const Icon(Icons.menu, color: AppColors.primary),
                        iconSize: 22,
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // BARRE DE RECHERCHE
                    Expanded(
                      child: TextField(
                        onChanged: (value) {
                          setState(() {
                            _searchQuery = value;
                            _updateMarkers();
                          });
                        },
                        style: const TextStyle(
                          fontSize: 15,
                          color: Colors.black87,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Rechercher un lieu...',
                          hintStyle: TextStyle(
                            fontSize: 15,
                            color: Colors.grey.shade400,
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: Colors.grey.shade400,
                            size: 22,
                          ),
                          filled: true,
                          fillColor: Colors.white,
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
                            borderSide: const BorderSide(
                              color: AppColors.primary,
                              width: 1.5,
                            ),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // BOUTON DASHBOARD ADMIN
                    if (_userRole == 'admin')
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.gradientPremium,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pushNamed(context, '/admin'),
                          icon: const Icon(Icons.dashboard, color: Colors.white),
                          iconSize: 22,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // FILTRES CATÉGORIES
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(
                        'Tous',
                        _activeFilters.isEmpty,
                        () => setState(() {
                          _activeFilters.clear();
                          _updateMarkers();
                        }),
                        isDark,
                      ),
                      const SizedBox(width: 8),
                      ..._getUniqueCategoryNames().map((category) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: _buildFilterChip(
                            category,
                            _activeFilters.contains(category),
                            () => _toggleFilter(category),
                            isDark,
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ✅ BOUTONS FLOTTANTS (MASQUÉS AU CLAVIER)
          if (!keyboardVisible)
            Positioned(
              bottom: _selectedPoi != null ? 420 : 100,
              right: 16,
              child: Column(
                children: [
                  // BOUTON +
                  if (_userRole == 'admin')
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: AppColors.gradientPrimary,
                        shape: BoxShape.circle,
                        boxShadow: AppColors.shadowGlow,
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: _openAddPlaceScreen,
                          borderRadius: BorderRadius.circular(26),
                          child: const Icon(
                            Icons.add,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ),
                  if (_userRole == 'admin') const SizedBox(height: 12),
                  
                  // MA POSITION
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _isLocating ? null : _goToMyLocation,
                        borderRadius: BorderRadius.circular(26),
                        child: Center(
                          child: _isLocating
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF6B7280),
                                  ),
                                )
                              : const Icon(
                                  Icons.my_location,
                                  color: Color(0xFF6B7280),
                                  size: 22,
                                ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // LAYERS
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _toggleLayersVisibility,
                        borderRadius: BorderRadius.circular(26),
                        child: Icon(
                          _showOnlyMyPois ? Icons.layers_clear : Icons.layers,
                          color: const Color(0xFF6B7280),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // TYPE CARTE
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _mapType = _mapType == MapType.normal
                                ? MapType.satellite
                                : MapType.normal;
                          });
                        },
                        borderRadius: BorderRadius.circular(26),
                        child: Icon(
                          _mapType == MapType.normal ? Icons.satellite : Icons.map,
                          color: const Color(0xFF6B7280),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // MODE JOUR/NUIT
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _toggleDarkMode,
                        borderRadius: BorderRadius.circular(26),
                        child: Icon(
                          _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                          color: const Color(0xFF6B7280),
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // POI DETAIL PANEL
          if (_selectedPoi != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                constraints: const BoxConstraints(maxHeight: 400),
                child: PlaceDetailScreen(
                  poi: _selectedPoi!,
                  userRole: _userRole,
                  authToken: _authToken,
                  onNavigate: _handleNavigation,
                  onEdit: () {},
                ),
              ),
            ),

          // SIDEBAR
          if (_isSidebarOpen) _buildSidebar(isDark),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap, bool isDark) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          gradient: isSelected ? AppColors.gradientPrimary : null,
          color: isSelected 
              ? null 
              : (isDark ? AppColors.surfaceDark : Colors.white),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected 
                ? Colors.transparent 
                : (isDark ? AppColors.borderDark : AppColors.border),
          ),
          boxShadow: isSelected ? AppColors.shadowGlow : AppColors.shadowSm,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isSelected 
                ? Colors.white 
                : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimary),
          ),
        ),
      ),
    );
  }

  Widget _buildSidebar(bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _isSidebarOpen = false),
      child: Container(
        color: Colors.black54,
        child: GestureDetector(
          onTap: () {},
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 280,
              decoration: BoxDecoration(
                color: isDark ? AppColors.backgroundDark : Colors.white,
                boxShadow: AppColors.shadowXl,
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        gradient: AppColors.gradientPrimary,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'MapDang',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(() => _isSidebarOpen = false),
                                icon: const Icon(Icons.close, color: Colors.white),
                              ),
                            ],
                          ),
                          if (_userRole == 'admin')
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha:0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Text(
                                'ADMIN',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1,
                                ),
                              ),
                            )
                          else
                            const Text(
                              'Étudiant',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                        ],
                      ),
                    ),

                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          if (_userRole == 'admin')
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: AppColors.warning.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.warning.withValues(alpha: 0.3),
                                ),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.warning_amber,
                                  color: AppColors.warning,
                                  size: 22,
                                ),
                                title: const Text(
                                  'Signalements',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                trailing: _pendingReportsCount > 0
                                    ? Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: const BoxDecoration(
                                          color: AppColors.warning,
                                          shape: BoxShape.circle,
                                        ),
                                        constraints: const BoxConstraints(
                                          minWidth: 24,
                                          minHeight: 24,
                                        ),
                                        child: Text(
                                          _pendingReportsCount.toString(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      )
                                    : null,
                                onTap: () {
                                  setState(() => _isSidebarOpen = false);
                                  Navigator.pushNamed(context, '/admin');
                                },
                              ),
                            ),
                          
                          if (_userRole == 'admin') const SizedBox(height: 16),
                          
                          ..._getUniqueCategoryNames().map((cat) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: isDark 
                                    ? AppColors.surfaceDark 
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 4,
                                ),
                                title: Text(
                                  cat,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: isDark 
                                        ? AppColors.textSecondaryDark 
                                        : const Color(0xFF64748B),
                                  ),
                                ),
                                trailing: Icon(
                                  Icons.chevron_right,
                                  color: isDark 
                                      ? AppColors.textHintDark 
                                      : const Color(0xFF94A3B8),
                                  size: 20,
                                ),
                                onTap: () {
                                  setState(() {
                                    _isSidebarOpen = false;
                                    _activeFilters.clear();
                                    _activeFilters.add(cat);
                                    _updateMarkers();
                                  });
                                },
                              ),
                            );
                          }),
                          
                          const SizedBox(height: 24),
                          
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildIconButton(
                                Icons.person,
                                () {
                                  setState(() => _isSidebarOpen = false);
                                  _showUserProfile();
                                },
                                isDark,
                                iconColor: AppColors.cyan,
                                backgroundColor: isDark 
                                    ? AppColors.cyan.withValues(alpha: 0.15)
                                    : const Color(0xFFE0F7FA),
                              ),
                              
                              if (_userRole == 'admin')
                                _buildIconButton(
                                  Icons.bar_chart,
                                  () {
                                    setState(() => _isSidebarOpen = false);
                                    _showStatsModal();
                                  },
                                  isDark,
                                  iconColor: const Color(0xFFBA68C8),
                                  backgroundColor: isDark 
                                      ? const Color(0xFFBA68C8).withValues(alpha: 0.15)
                                      : const Color(0xFFF3E5F5),
                                ),
                              
                              _buildIconButton(
                                Icons.settings,
                                () {
                                  setState(() => _isSidebarOpen = false);
                                  _showSettingsModal();
                                },
                                isDark,
                                iconColor: const Color(0xFF4CAF50),
                                backgroundColor: isDark 
                                    ? const Color(0xFF4CAF50).withValues(alpha: 0.15)
                                    : const Color(0xFFE8F5E9),
                              ),
                            ],
                          ),
                          
                          const SizedBox(height: 24),
                          
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: isDark 
                                  ? AppColors.surfaceDark 
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _isDarkMode ? Icons.dark_mode : Icons.light_mode,
                                  color: isDark 
                                      ? AppColors.textSecondaryDark 
                                      : const Color(0xFF64748B),
                                  size: 20,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    'Mode Sombre',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: isDark 
                                          ? AppColors.textSecondaryDark 
                                          : const Color(0xFF64748B),
                                    ),
                                  ),
                                ),
                                Switch(
                                  value: _isDarkMode,
                                  onChanged: (_) => _toggleDarkMode(),
                                  activeColor: AppColors.primary,
                                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 16),
                          
                          Container(
                            decoration: BoxDecoration(
                              color: AppColors.error.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.error.withValues(alpha:0.3),
                              ),
                            ),
                            child: ListTile(
                              leading: const Icon(
                                Icons.logout,
                                color: AppColors.error,
                                size: 20,
                              ),
                              title: const Text(
                                'Déconnexion',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.error,
                                ),
                              ),
                              onTap: () async {
                                final prefs = await SharedPreferences.getInstance();
                                await prefs.clear();
                                if (!mounted) return;
                                Navigator.pushReplacementNamed(context, '/onboarding');
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: isDark ? AppColors.borderDark : AppColors.border,
                          ),
                        ),
                      ),
                      child: Text(
                        'MapDang © 2025\nUniversité de Ngaoundéré',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.textHintDark : AppColors.textHint,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onTap, bool isDark,
      {Color? iconColor, Color? backgroundColor}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: backgroundColor ?? 
              (isDark 
                  ? AppColors.surfaceDark 
                  : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          color: iconColor ?? 
              (isDark 
                  ? AppColors.textSecondaryDark 
                  : const Color(0xFF64748B)),
          size: 22,
        ),
      ),
    );
  }

  static const String _minimalMapStyle = '''
  [
    {
      "featureType": "poi",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "poi.business",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "poi.park",
      "stylers": [{"visibility": "off"}]
    }
  ]
  ''';

  static const String _darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#212121"}]
    },
    {
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#757575"}]
    },
    {
      "elementType": "labels.text.stroke",
      "stylers": [{"color": "#212121"}]
    },
    {
      "featureType": "poi",
      "stylers": [{"visibility": "off"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry.fill",
      "stylers": [{"color": "#2c2c2c"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#000000"}]
    }
  ]
  ''';

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}