// lib/features/admin/screens/add_place_screen.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mapdang_mobile/core/theme/app_colors.dart';
import 'package:mapdang_mobile/core/constants/app_constants.dart';
import 'package:mapdang_mobile/core/services/api_service.dart';
import 'package:mapdang_mobile/features/admin/widgets/place_form.dart';

class AddPlaceScreen extends StatefulWidget {
  final String? poiId; // Si fourni, mode édition
  final Map<String, dynamic>? existingPoi; // Données existantes
  final List<Map<String, dynamic>> categories;
  final String authToken;

  const AddPlaceScreen({
    super.key,
    this.poiId,
    this.existingPoi,
    required this.categories,
    required this.authToken,
  });

  @override
  State<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends State<AddPlaceScreen> {
  GoogleMapController? _mapController;
  LatLng? _selectedLocation;
  final Set<Marker> _markers = {};
  bool _showForm = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Si mode édition, initialiser avec la position existante
    if (widget.existingPoi != null) {
      _selectedLocation = LatLng(
        widget.existingPoi!['lat'] as double,
        widget.existingPoi!['lng'] as double,
      );
      _addMarker(_selectedLocation!);
    }
  }

  void _addMarker(LatLng position) {
    setState(() {
      _markers.clear();
      _markers.add(
        Marker(
          markerId: const MarkerId('selected_location'),
          position: position,
          draggable: true,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRose),
          onDragEnd: (newPosition) {
            setState(() => _selectedLocation = newPosition);
          },
        ),
      );
      _selectedLocation = position;
    });
  }

  void _onMapTap(LatLng position) {
    if (!_showForm) {
      _addMarker(position);
      // Animer vers la position sélectionnée
      _mapController?.animateCamera(
        CameraUpdate.newLatLngZoom(position, AppConstants.selectedPoiZoom),
      );
    }
  }

  Future<void> _handleSubmit(Map<String, dynamic> formData) async {
    if (_selectedLocation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner une position sur la carte'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final apiService = ApiService();
      final poiData = {
        'name': formData['name'],
        'description': formData['description'],
        'categoryId': int.parse(formData['category']),
        'lat': _selectedLocation!.latitude,
        'lng': _selectedLocation!.longitude,
        'image': formData['image'],
      };

      if (widget.poiId != null) {
        // Mode édition
        await apiService.updatePoi(widget.poiId!, poiData, widget.authToken);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Lieu mis à jour avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
      } else {
        // Mode création
        await apiService.createPoi(poiData, widget.authToken);
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Lieu créé avec succès'),
            backgroundColor: AppColors.success,
          ),
        );
      }

      // Retour à l'écran précédent avec succès
      Navigator.pop(context, true);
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
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.poiId != null;

    return Scaffold(
      body: Stack(
        children: [
          // Carte Google Maps
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedLocation ?? AppConstants.campusCenter,
              zoom: AppConstants.defaultZoom,
            ),
            markers: _markers,
            onMapCreated: (controller) {
              _mapController = controller;
            },
            onTap: _onMapTap,
            myLocationEnabled: true,
            myLocationButtonEnabled: false,
            zoomControlsEnabled: false,
            mapToolbarEnabled: false,
          ),

          // Header avec gradient
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.6),
                    Colors.transparent,
                  ],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      // Bouton retour
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: AppColors.shadowMd,
                        ),
                        child: IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Titre
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: AppColors.shadowMd,
                          ),
                          child: Text(
                            isEditing ? 'Modifier le lieu' : 'Ajouter un lieu',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Instruction flottante
          if (!_showForm && _selectedLocation == null)
            Positioned(
              top: 120,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.shadowGlow,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.touch_app, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Touchez la carte pour sélectionner l\'emplacement',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Bouton "Ma position"
          Positioned(
            bottom: _showForm ? 500 : 100,
            right: 20,
            child: FloatingActionButton(
              heroTag: 'my_location',
              backgroundColor: Colors.white,
              onPressed: () async {
                
              },
              child: const Icon(Icons.my_location, color: AppColors.primary),
            ),
          ),

          // Bouton "Continuer" (si position sélectionnée)
          if (_selectedLocation != null && !_showForm)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Container(
                decoration: BoxDecoration(
                  gradient: AppColors.gradientPrimary,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: AppColors.shadowGlow,
                ),
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _showForm = true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Continuer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),

          // Bottom Sheet du formulaire
          if (_showForm)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.7,
                child: PlaceForm(
                  initialName: widget.existingPoi?['name'],
                  initialDescription: widget.existingPoi?['description'],
                  initialCategory: widget.existingPoi?['categoryId']?.toString(),
                  initialImage: widget.existingPoi?['image'],
                  categories: widget.categories,
                  isEditing: isEditing,
                  onSubmit: _handleSubmit,
                  onCancel: () {
                    setState(() => _showForm = false);
                  },
                ),
              ),
            ),

          // Loading overlay
          if (_isLoading)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _mapController?.dispose();
    super.dispose();
  }
}