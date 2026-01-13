// lib/core/services/mock_data.dart - ✅ COORDONNÉES EXACTES CAMPUS

/// Service de données mockées - GPS BASÉS SUR LES COORDONNÉES EXACTES
class MockDataService {
  static final MockDataService _instance = MockDataService._internal();
  factory MockDataService() => _instance;
  MockDataService._internal();

  // ========================================
  // CATÉGORIES MOCKÉES
  // ========================================
  static final List<Map<String, dynamic>> mockCategories = [
    {
      'id': 1,
      'name': 'Amphithéâtre',
      'description': 'Salles de cours magistraux',
      'color': '#3B82F6',
      'icon': 'graduation_cap',
      'poiCount': 3,
    },
    {
      'id': 2,
      'name': 'Restaurant',
      'description': 'Points de restauration',
      'color': '#F97316',
      'icon': 'restaurant',
      'poiCount': 2,
    },
    {
      'id': 3,
      'name': 'Administration',
      'description': 'Bureaux administratifs',
      'color': '#EF4444',
      'icon': 'business',
      'poiCount': 3,
    },
    {
      'id': 4,
      'name': 'Bibliothèque',
      'description': 'Centres de documentation',
      'color': '#8B5CF6',
      'icon': 'book',
      'poiCount': 1,
    },
    {
      'id': 5,
      'name': 'Résidence',
      'description': 'Logements étudiants',
      'color': '#10B981',
      'icon': 'home',
      'poiCount': 2,
    },
    {
      'id': 6,
      'name': 'Laboratoire',
      'description': 'Salles de travaux pratiques',
      'color': '#06B6D4',
      'icon': 'science',
      'poiCount': 3,
    },
  ];

  // ========================================
  // ✅ POIs MOCKÉS - COORDONNÉES EXACTES CAMPUS
  // Centre : 7.418812°N, 13.540098°E (Position exacte du marqueur violet)
  // ========================================
  static final List<Map<String, dynamic>> mockPois = [
    // ✅ AMPHITHÉÂTRES (Zone centrale campus)
    {
      'id': '1',
      'name': 'Amphithéâtre 500',
      'description': 'Grand amphithéâtre de 500 places - Faculté des Sciences',
      'category': {'id': 1, 'name': 'Amphithéâtre'},
      'lat': 7.418812,  // ✅ Centre exact campus
      'lng': 13.540098,
      'image': 'https://picsum.photos/400/200?random=1',
      'courses': [
        {
          'id': 'c1',
          'name': 'Mathématiques Générales',
          'code': 'MAT101',
          'professor': 'Dr. Ngono',
          'startTime': '08:00',
          'endTime': '10:00',
          'day': 'Lundi',
          'room': 'Amphithéâtre 500',
        },
      ],
    },
    {
      'id': '2',
      'name': 'Amphithéâtre 300',
      'description': 'Amphithéâtre moyen - Zone ESMV',
      'category': {'id': 1, 'name': 'Amphithéâtre'},
      'lat': 7.419500,  // ✅ Légèrement au nord
      'lng': 13.540500,
      'image': 'https://picsum.photos/400/200?random=2',
      'courses': [],
    },
    {
      'id': '3',
      'name': 'Amphithéâtre A - École des Sciences',
      'description': 'Amphithéâtre moderne - École des Sciences et de Médecine',
      'category': {'id': 1, 'name': 'Amphithéâtre'},
      'lat': 7.420200,  // ✅ Zone École des Sciences
      'lng': 13.539800,
      'image': 'https://picsum.photos/400/200?random=3',
      'courses': [],
    },

    // ✅ RESTAURANTS (Campus universitaire)
    {
      'id': '4',
      'name': 'Restaurant Universitaire Principal',
      'description': 'Restaurant principal du campus avec menu varié',
      'category': {'id': 2, 'name': 'Restaurant'},
      'lat': 7.417800,  // ✅ Sud du campus
      'lng': 13.540300,
      'image': 'https://picsum.photos/400/200?random=4',
      'courses': null,
    },
    {
      'id': '5',
      'name': 'Cafétéria Sciences',
      'description': 'Point de restauration rapide près ENSAI',
      'category': {'id': 2, 'name': 'Restaurant'},
      'lat': 7.419000,  // ✅ Près zone ENSAI
      'lng': 13.540600,
      'image': 'https://picsum.photos/400/200?random=5',
      'courses': null,
    },

    // ✅ ADMINISTRATION (Zone Direction IUT)
    {
      'id': '6',
      'name': 'Direction de l\'IUT de Ngaoundéré',
      'description': 'Direction générale de l\'IUT',
      'category': {'id': 3, 'name': 'Administration'},
      'lat': 7.420500,  // ✅ Nord-ouest campus
      'lng': 13.539500,
      'image': 'https://picsum.photos/400/200?random=6',
      'courses': null,
    },
    {
      'id': '7',
      'name': 'Secrétariat Général ENSAI',
      'description': 'Services administratifs ENSAI',
      'category': {'id': 3, 'name': 'Administration'},
      'lat': 7.419200,  // ✅ Zone ENSAI centrale
      'lng': 13.540100,
      'image': 'https://picsum.photos/400/200?random=7',
      'courses': null,
    },
    {
      'id': '8',
      'name': 'Service Scolarité',
      'description': 'Gestion des dossiers étudiants',
      'category': {'id': 3, 'name': 'Administration'},
      'lat': 7.420000,  // ✅ Proche direction IUT
      'lng': 13.539700,
      'image': 'https://picsum.photos/400/200?random=8',
      'courses': null,
    },

    // ✅ BIBLIOTHÈQUE
    {
      'id': '9',
      'name': 'Bibliothèque Centrale',
      'description': 'Bibliothèque principale avec collection complète',
      'category': {'id': 4, 'name': 'Bibliothèque'},
      'lat': 7.418600,  // ✅ Zone centrale campus
      'lng': 13.540400,
      'image': 'https://picsum.photos/400/200?random=9',
      'courses': null,
    },

    // ✅ RÉSIDENCES (Cité Universitaire)
    {
      'id': '10',
      'name': 'Cité Universitaire',
      'description': 'Résidence principale des étudiants',
      'category': {'id': 5, 'name': 'Résidence'},
      'lat': 7.417200,  // ✅ Sud du campus
      'lng': 13.540500,
      'image': 'https://picsum.photos/400/200?random=10',
      'courses': null,
    },
    {
      'id': '11',
      'name': 'Résidence Universitaire Bloc B',
      'description': 'Logement étudiant - Bloc B',
      'category': {'id': 5, 'name': 'Résidence'},
      'lat': 7.417000,  // ✅ À côté de la cité
      'lng': 13.540800,
      'image': 'https://picsum.photos/400/200?random=11',
      'courses': null,
    },

    // ✅ LABORATOIRES (Zone ENSAI, IUT, ESMV)
    {
      'id': '12',
      'name': 'Laboratoire Informatique - ENSAI',
      'description': 'Salle équipée pour les TPs d\'informatique',
      'category': {'id': 6, 'name': 'Laboratoire'},
      'lat': 7.419100,  // ✅ Zone ENSAI
      'lng': 13.540000,
      'image': 'https://picsum.photos/400/200?random=12',
      'courses': [
        {
          'id': 'c2',
          'name': 'Algorithmique',
          'code': 'INF201',
          'professor': 'Dr. Talla',
          'startTime': '14:00',
          'endTime': '16:00',
          'day': 'Mardi',
          'room': 'Labo Info',
        },
      ],
    },
    {
      'id': '13',
      'name': 'Laboratoire Chimie',
      'description': 'Laboratoire de travaux pratiques de chimie',
      'category': {'id': 6, 'name': 'Laboratoire'},
      'lat': 7.420800,  // ✅ Zone École des Sciences
      'lng': 13.540200,
      'image': 'https://picsum.photos/400/200?random=13',
      'courses': [],
    },
    {
      'id': '14',
      'name': 'Laboratoire de Physique',
      'description': 'Laboratoire équipé pour les TPs de physique',
      'category': {'id': 6, 'name': 'Laboratoire'},
      'lat': 7.420700,  // ✅ École des Sciences
      'lng': 13.539600,
      'image': 'https://picsum.photos/400/200?random=14',
      'courses': [],
    },
  ];

  // ========================================
  // SIGNALEMENTS MOCKÉS
  // ========================================
  static final List<Map<String, dynamic>> mockReports = [
    {
      'id': 'r1',
      'poiId': '1',
      'poiName': 'Amphithéâtre 500',
      'message': 'Le projecteur ne fonctionne plus depuis ce matin',
      'status': 'pending',
      'date': DateTime.now().subtract(const Duration(hours: 2)).toIso8601String(),
    },
    {
      'id': 'r2',
      'poiId': '4',
      'poiName': 'Restaurant Universitaire Principal',
      'message': 'Horaires d\'ouverture incorrects sur la carte',
      'status': 'pending',
      'date': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
    },
    {
      'id': 'r3',
      'poiId': '9',
      'poiName': 'Bibliothèque Centrale',
      'message': 'La bibliothèque ferme maintenant à 19h au lieu de 18h',
      'status': 'resolved',
      'date': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
    },
  ];

  // ========================================
  // MÉTHODES D'ACCÈS
  // ========================================

  Future<List<Map<String, dynamic>>> getPois() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return List<Map<String, dynamic>>.from(mockPois);
  }

  Future<List<Map<String, dynamic>>> getCategories() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List<Map<String, dynamic>>.from(mockCategories);
  }

  Future<List<Map<String, dynamic>>> getReports() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return List<Map<String, dynamic>>.from(mockReports);
  }

  Future<Map<String, dynamic>> createPoi(Map<String, dynamic> poiData) async {
    await Future.delayed(const Duration(milliseconds: 800));
    
    final newPoi = {
      'id': 'poi_${DateTime.now().millisecondsSinceEpoch}',
      ...poiData,
      'courses': [],
    };
    
    mockPois.add(newPoi);
    return newPoi;
  }

  Future<Map<String, dynamic>> updatePoi(String id, Map<String, dynamic> poiData) async {
    await Future.delayed(const Duration(milliseconds: 600));
    
    final index = mockPois.indexWhere((p) => p['id'] == id);
    if (index != -1) {
      mockPois[index] = {
        ...mockPois[index],
        ...poiData,
      };
      return mockPois[index];
    }
    throw Exception('POI non trouvé');
  }

  Future<void> deletePoi(String id) async {
    await Future.delayed(const Duration(milliseconds: 500));
    mockPois.removeWhere((p) => p['id'] == id);
  }

  Future<Map<String, dynamic>> addCourse(String poiId, Map<String, dynamic> courseData) async {
    await Future.delayed(const Duration(milliseconds: 600));
    
    final newCourse = {
      'id': 'course_${DateTime.now().millisecondsSinceEpoch}',
      ...courseData,
    };
    
    final poiIndex = mockPois.indexWhere((p) => p['id'] == poiId);
    if (poiIndex != -1) {
      final courses = mockPois[poiIndex]['courses'] as List? ?? [];
      courses.add(newCourse);
      mockPois[poiIndex]['courses'] = courses;
    }
    
    return newCourse;
  }

  Future<void> sendReport(String poiId, String poiName, String message) async {
    await Future.delayed(const Duration(milliseconds: 700));
    
    final newReport = {
      'id': 'report_${DateTime.now().millisecondsSinceEpoch}',
      'poiId': poiId,
      'poiName': poiName,
      'message': message,
      'status': 'pending',
      'date': DateTime.now().toIso8601String(),
    };
    
    mockReports.add(newReport);
  }

  Future<void> resolveReport(String reportId) async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    final index = mockReports.indexWhere((r) => r['id'] == reportId);
    if (index != -1) {
      mockReports[index]['status'] = 'resolved';
    }
  }

  Future<Map<String, dynamic>> getItinerary(
    double fromLat,
    double fromLng,
    double toLat,
    double toLng,
  ) async {
    await Future.delayed(const Duration(milliseconds: 1000));
    
    final List<List<double>> path = [];
    const int steps = 10;
    
    for (int i = 0; i <= steps; i++) {
      final ratio = i / steps;
      final lat = fromLat + (toLat - fromLat) * ratio;
      final lng = fromLng + (toLng - fromLng) * ratio;
      path.add([lat, lng]);
    }
    
    return {
      'path': path,
      'steps': [
        {
          'instruction': 'Dirigez-vous vers le nord',
          'distance': '150 m',
          'duration': '2 min',
        },
        {
          'instruction': 'Tournez à droite',
          'distance': '80 m',
          'duration': '1 min',
        },
        {
          'instruction': 'Continuez tout droit',
          'distance': '120 m',
          'duration': '2 min',
        },
        {
          'instruction': 'Vous êtes arrivé',
          'distance': '0 m',
          'duration': '0 min',
        },
      ],
    };
  }
}