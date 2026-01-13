// lib/core/constants/app_constants.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';

class AppConstants {
  // ========================================
  // API CONFIGURATION
  // ========================================
  static const String baseUrl = 'http://localhost:3000'; // Remplace par ton URL
  
  // ========================================
  // MAP CONFIGURATION
  // ========================================
  static const String googleMapsApiKey = 'AIzaSyB5_i1tY_5TO730Vl-FbfL5dVSLOFMPbwU';
  
  // Centre du campus (Université de Ngaoundéré)
  static const LatLng campusCenter = LatLng(7.3775, 13.5853);
  static const double defaultZoom = 16.5;
  static const double navigationZoom = 18.0;
  static const double selectedPoiZoom = 17.5;
  
  // Bounds du campus
  static const LatLng campusSouthWest = LatLng(7.3755, 13.5830);
  static const LatLng campusNorthEast = LatLng(7.3795, 13.5870);
  
  // ========================================
  // ANIMATIONS
  // ========================================
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  static const Duration mapAnimationDuration = Duration(milliseconds: 1500);
  
  // ========================================
  // UI CONSTANTS
  // ========================================
  static const double borderRadius = 16.0;
  static const double borderRadiusLg = 24.0;
  static const double borderRadiusXl = 32.0;
  
  static const double paddingSm = 8.0;
  static const double paddingMd = 16.0;
  static const double paddingLg = 24.0;
  static const double paddingXl = 32.0;
  
  // ========================================
  // CATEGORIES (FALLBACK SI PAS DE DB)
  // ========================================
  static const Map<String, String> defaultCategories = {
    'Amphithéâtre': '#3B82F6', // blue
    'Restaurant': '#F97316', // orange
    'Administration': '#EF4444', // red
    'Résidence': '#10B981', // emerald
    'Bibliothèque': '#8B5CF6', // violet
    'Laboratoire': '#06B6D4', // cyan
    'Sport': '#F59E0B', // amber
    'Santé': '#EC4899', // pink
    'Autre': '#6B7280', // gray
  };
  
  // ========================================
  // VALIDATION
  // ========================================
  static const int maxPoiNameLength = 100;
  static const int maxPoiDescriptionLength = 500;
  static const int maxReportMessageLength = 1000;
  
  // ========================================
  // DAYS OF WEEK (POUR LES COURS)
  // ========================================
  static const List<String> daysOfWeek = [
    'Lundi',
    'Mardi',
    'Mercredi',
    'Jeudi',
    'Vendredi',
    'Samedi',
    'Dimanche',
  ];
  
  // ========================================
  // USER ROLES
  // ========================================
  static const String roleStudent = 'student';
  static const String roleAdmin = 'admin';
  static const String roleGuest = 'guest';
  
  // ========================================
  // STORAGE KEYS
  // ========================================
  static const String keyAuthToken = 'auth_token';
  static const String keyUserRole = 'user_role';
  static const String keyDarkMode = 'dark_mode';
  static const String keyShowExternalPois = 'show_external_pois';
  static const String keyMapType = 'map_type';
}