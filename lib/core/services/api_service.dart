// lib/core/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mapdang_mobile/core/constants/app_constants.dart';
import 'package:mapdang_mobile/core/services/mock_data.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();
  
  final String _baseUrl = AppConstants.baseUrl;
  
  // ========================================
  // MODE DÉVELOPPEMENT (SANS BACKEND)
  // ⚠️ Mettre à false quand le backend sera prêt
  // ========================================
  static const bool useMockData = true;
  final _mockService = MockDataService();

  
  // ========================================
  // HELPER METHODS
  // ========================================
  
  Map<String, String> _headers({String? token}) {
    final headers = {
      'Content-Type': 'application/json',
    };
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }
  
  Future<dynamic> _handleResponse(http.Response response) async {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return null;
      return json.decode(response.body);
    } else {
      throw Exception('API Error: ${response.statusCode} - ${response.body}');
    }
  }
  
  // ========================================
  // AUTHENTICATION
  // ========================================
  
  Future<String> login(String email, String password) async {
    if (useMockData) {
      // Mode mock : accepter admin@mapdang.cm / admin123
      await Future.delayed(const Duration(milliseconds: 800));
      if (email == 'admin@mapdang.cm' && password == 'admin123') {
        return 'fake_token_${DateTime.now().millisecondsSinceEpoch}';
      }
      throw Exception('Identifiants incorrects');
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/login'),
        headers: _headers(),
        body: json.encode({'email': email, 'password': password}),
      );
      final data = await _handleResponse(response);
      return data['token'] as String;
    } catch (e) {
      throw Exception('Erreur de connexion: $e');
    }
  }
  
  Future<void> register(String email, String password, String name) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 800));
      return; // Simuler succès
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/register'),
        headers: _headers(),
        body: json.encode({
          'email': email,
          'password': password,
          'name': name,
        }),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur d\'inscription: $e');
    }
  }
  
  // ========================================
  // POIS (POINTS OF INTEREST)
  // ========================================
  
  Future<List<dynamic>> getPois() async {
    if (useMockData) {
      return await _mockService.getPois();
    }
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/pois'),
        headers: _headers(),
      );
      final data = await _handleResponse(response);
      return data as List<dynamic>;
    } catch (e) {
      return [];
    }
  }
  
  Future<dynamic> createPoi(Map<String, dynamic> poiData, String token) async {
    if (useMockData) {
      return await _mockService.createPoi(poiData);
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/pois'),
        headers: _headers(token: token),
        body: json.encode(poiData),
      );
      return await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur création POI: $e');
    }
  }
  
  Future<dynamic> updatePoi(String id, Map<String, dynamic> poiData, String token) async {
    if (useMockData) {
      return await _mockService.updatePoi(id, poiData);
    }
    
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/pois/$id'),
        headers: _headers(token: token),
        body: json.encode(poiData),
      );
      return await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur mise à jour POI: $e');
    }
  }
  
  Future<void> deletePoi(String id, String token) async {
    if (useMockData) {
      return await _mockService.deletePoi(id);
    }
    
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/pois/$id'),
        headers: _headers(token: token),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur suppression POI: $e');
    }
  }
  
  // ========================================
  // CATEGORIES
  // ========================================
  
  Future<List<dynamic>> getCategories() async {
    if (useMockData) {
      return await _mockService.getCategories();
    }
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/categories'),
        headers: _headers(),
      );
      final data = await _handleResponse(response);
      return data as List<dynamic>;
    } catch (e) {
      return [];
    }
  }
  
  Future<dynamic> createCategory(
    String name,
    String description,
    String color,
    String icon,
    String token,
  ) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      return {
        'id': DateTime.now().millisecondsSinceEpoch,
        'name': name,
        'description': description,
        'color': color,
        'icon': icon,
      };
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/categories'),
        headers: _headers(token: token),
        body: json.encode({
          'name': name,
          'description': description,
          'color': color,
          'icon': icon,
        }),
      );
      return await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur création catégorie: $e');
    }
  }
  
  Future<dynamic> updateCategory(
    int id,
    Map<String, dynamic> categoryData,
    String token,
  ) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 600));
      return {...categoryData, 'id': id};
    }
    
    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/api/categories/$id'),
        headers: _headers(token: token),
        body: json.encode(categoryData),
      );
      return await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur mise à jour catégorie: $e');
    }
  }
  
  Future<void> deleteCategory(int id, String token) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }
    
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/categories/$id'),
        headers: _headers(token: token),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur suppression catégorie: $e');
    }
  }
  
  // ========================================
  // COURSES
  // ========================================
  
  Future<dynamic> addCourse(
    String poiId,
    Map<String, dynamic> courseData,
    String token,
  ) async {
    if (useMockData) {
      return await _mockService.addCourse(poiId, courseData);
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/pois/$poiId/courses'),
        headers: _headers(token: token),
        body: json.encode(courseData),
      );
      return await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur ajout cours: $e');
    }
  }
  
  Future<void> deleteCourse(String poiId, String courseId, String token) async {
    if (useMockData) {
      await Future.delayed(const Duration(milliseconds: 500));
      return;
    }
    
    try {
      final response = await http.delete(
        Uri.parse('$_baseUrl/api/pois/$poiId/courses/$courseId'),
        headers: _headers(token: token),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur suppression cours: $e');
    }
  }
  
  // ========================================
  // REPORTS (SIGNALEMENTS)
  // ========================================
  
  Future<void> sendReport(
    String poiId,
    String poiName,
    String message,
    String? token,
  ) async {
    if (useMockData) {
      return await _mockService.sendReport(poiId, poiName, message);
    }
    
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/api/reports'),
        headers: _headers(token: token),
        body: json.encode({
          'poiId': poiId,
          'poiName': poiName,
          'message': message,
        }),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur envoi signalement: $e');
    }
  }
  
  Future<List<dynamic>> getReports(String token) async {
    if (useMockData) {
      return await _mockService.getReports();
    }
    
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/api/reports'),
        headers: _headers(token: token),
      );
      final data = await _handleResponse(response);
      return data as List<dynamic>;
    } catch (e) {
      return [];
    }
  }
  
  Future<void> resolveReport(String reportId, String token) async {
    if (useMockData) {
      return await _mockService.resolveReport(reportId);
    }
    
    try {
      final response = await http.patch(
        Uri.parse('$_baseUrl/api/reports/$reportId/resolve'),
        headers: _headers(token: token),
      );
      await _handleResponse(response);
    } catch (e) {
      throw Exception('Erreur résolution signalement: $e');
    }
  }
  
  // ========================================
  // ITINERARY (NAVIGATION)
  // ========================================
  
  Future<Map<String, dynamic>> getItinerary(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) async {
    if (useMockData) {
      return await _mockService.getItinerary(fromLat, fromLng, toLat, toLng);
    }
    
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl/api/itinerary?fromLat=$fromLat&fromLng=$fromLng&toLat=$toLat&toLng=$toLng',
        ),
        headers: _headers(),
      );
      final data = await _handleResponse(response);
      return data as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Erreur calcul itinéraire: $e');
    }
  }
}