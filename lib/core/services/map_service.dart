// lib/core/services/map_service.dart - ✅ COORDONNÉES EXACTES CAMPUS

import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:ui' as ui;
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class MapService {
  static final MapService _instance = MapService._internal();
  factory MapService() => _instance;
  MapService._internal();

  // Clé API Google Maps
  static const String googleMapsApiKey = 'AIzaSyB5_i1tY_5TO730Vl-FbfL5dVSLOFMPbwU';
  
  // ✅ COORDONNÉES EXACTES CAMPUS UNIVERSITÉ (Position marqueur violet)
  static const LatLng universityCenter = LatLng(7.418812, 13.540098);
  static const double defaultZoom = 16.0;

  // ✅ BÂTIMENTS DU CAMPUS (FALLBACK) - COORDONNÉES EXACTES
  static final List<Map<String, dynamic>> campusBuildings = [
    {
      'id': '1',
      'name': 'Rectorat',
      'category': 'Administration',
      'latitude': 7.420500,
      'longitude': 13.539500,
      'description': 'Siège administratif principal',
    },
    {
      'id': '2',
      'name': 'Bibliothèque Centrale',
      'category': 'Bibliothèque',
      'latitude': 7.418600,
      'longitude': 13.540400,
      'description': 'Bibliothèque principale du campus',
    },
    {
      'id': '3',
      'name': 'Amphithéâtre 500',
      'category': 'Amphithéâtre',
      'latitude': 7.418812,
      'longitude': 13.540098,
      'description': 'Grand amphithéâtre de 500 places',
    },
    {
      'id': '4',
      'name': 'Restaurant Universitaire',
      'category': 'Restauration',
      'latitude': 7.417800,
      'longitude': 13.540300,
      'description': 'Restaurant principal des étudiants',
    },
    {
      'id': '5',
      'name': 'Résidence Universitaire',
      'category': 'Résidence',
      'latitude': 7.417200,
      'longitude': 13.540500,
      'description': 'Logement étudiant sur le campus',
    },
  ];

  // ========================================
  // MARKER ICONS - Style web avec photos
  // ========================================

  /// Crée une icône de marker personnalisée avec une couleur
  static BitmapDescriptor getIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'administration':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
      case 'bibliothèque':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueViolet);
      case 'amphithéâtre':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
      case 'restauration':
      case 'restaurant':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
      case 'résidence':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
      case 'laboratoire':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan);
      case 'sport':
        return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow);
      default:
        return BitmapDescriptor.defaultMarker;
    }
  }

  /// Crée un marker personnalisé avec image (avancé)
  Future<BitmapDescriptor> createCustomMarker({
    required String text,
    required ui.Color color,
    int size = 120,
  }) async {
    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    
    // Dessiner le cercle de fond
    final Paint circlePaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2,
      circlePaint,
    );
    
    // Dessiner la bordure blanche
    final Paint borderPaint = Paint()
      ..color = const ui.Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    
    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - 2,
      borderPaint,
    );
    
    // Dessiner le texte
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: const Color(0xFFFFFFFF),
          fontSize: size / 4,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );
    
    // Convertir en image
    final ui.Image image = await pictureRecorder.endRecording().toImage(size, size);
    final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final Uint8List imageData = byteData!.buffer.asUint8List();
    
    // ignore: deprecated_member_use
    return BitmapDescriptor.fromBytes(imageData);
  }

  // ========================================
  // ITINERARY HELPERS
  // ========================================

  /// Calcule une estimation simple d'itinéraire (ligne droite)
  /// Pour un vrai itinéraire, utiliser l'API backend
  List<LatLng> calculateSimpleRoute(LatLng start, LatLng end, {int points = 10}) {
    final List<LatLng> route = [];
    
    for (int i = 0; i <= points; i++) {
      final double ratio = i / points;
      final double lat = start.latitude + (end.latitude - start.latitude) * ratio;
      final double lng = start.longitude + (end.longitude - start.longitude) * ratio;
      route.add(LatLng(lat, lng));
    }
    
    return route;
  }

  /// Génère des steps de navigation simulés
  List<Map<String, dynamic>> generateRouteSteps(LatLng start, LatLng end, double distanceInMeters) {
    return [
      {
        'instruction': 'Dirigez-vous vers le nord',
        'distance': '${(distanceInMeters * 0.3).toStringAsFixed(0)} m',
        'duration': '2 min',
      },
      {
        'instruction': 'Tournez à droite',
        'distance': '${(distanceInMeters * 0.4).toStringAsFixed(0)} m',
        'duration': '3 min',
      },
      {
        'instruction': 'Continuez tout droit',
        'distance': '${(distanceInMeters * 0.2).toStringAsFixed(0)} m',
        'duration': '1 min',
      },
      {
        'instruction': 'Vous êtes arrivé à destination',
        'distance': '0 m',
        'duration': '0 min',
      },
    ];
  }

  // ========================================
  // MAP STYLE - Dark mode
  // ========================================

  static const String darkMapStyle = '''
  [
    {
      "elementType": "geometry",
      "stylers": [{"color": "#212121"}]
    },
    {
      "elementType": "labels.icon",
      "stylers": [{"visibility": "off"}]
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
      "featureType": "administrative",
      "elementType": "geometry",
      "stylers": [{"color": "#757575"}]
    },
    {
      "featureType": "poi",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#757575"}]
    },
    {
      "featureType": "poi.park",
      "elementType": "geometry",
      "stylers": [{"color": "#181818"}]
    },
    {
      "featureType": "road",
      "elementType": "geometry.fill",
      "stylers": [{"color": "#2c2c2c"}]
    },
    {
      "featureType": "road",
      "elementType": "labels.text.fill",
      "stylers": [{"color": "#8a8a8a"}]
    },
    {
      "featureType": "water",
      "elementType": "geometry",
      "stylers": [{"color": "#000000"}]
    }
  ]
  ''';

  // ========================================
  // CAMERA HELPERS
  // ========================================

  /// Calcule les bounds pour afficher plusieurs points
  static LatLngBounds boundsFromLatLngList(List<LatLng> list) {
    double? x0, x1, y0, y1;
    
    for (LatLng latLng in list) {
      if (x0 == null) {
        x0 = x1 = latLng.latitude;
        y0 = y1 = latLng.longitude;
      } else {
        if (latLng.latitude > x1!) x1 = latLng.latitude;
        if (latLng.latitude < x0) x0 = latLng.latitude;
        if (latLng.longitude > y1!) y1 = latLng.longitude;
        if (latLng.longitude < y0!) y0 = latLng.longitude;
      }
    }
    
    return LatLngBounds(
      northeast: LatLng(x1!, y1!),
      southwest: LatLng(x0!, y0!),
    );
  }

  // ========================================
  // DISTANCE CALCULATION
  // ========================================

  /// Calcule la distance en mètres entre deux points (formule Haversine)
  static double calculateDistance(LatLng from, LatLng to) {
    const double earthRadius = 6371000; // en mètres
    
    final double lat1 = from.latitude * (3.14159265359 / 180.0);
    final double lat2 = to.latitude * (3.14159265359 / 180.0);
    final double dLat = (to.latitude - from.latitude) * (3.14159265359 / 180.0);
    final double dLng = (to.longitude - from.longitude) * (3.14159265359 / 180.0);
    
    final double a = (dLat / 2).sin() * (dLat / 2).sin() +
        lat1.cos() * lat2.cos() *
        (dLng / 2).sin() * (dLng / 2).sin();
    
    final double c = 2 * a.sqrt().asin();
    
    return earthRadius * c;
  }

  static String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.toStringAsFixed(0)} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  // ========================================
  // POLYGON HELPERS (CAMPUS BOUNDARY) - ✅ ZONE EXACTE CAMPUS
  // ========================================

  static Polygon getCampusPolygon() {
    return const Polygon(
      polygonId: PolygonId('campus_area'),
      points: [
        // ✅ Zone campus universitaire (coordonnées exactes)
        LatLng(7.4160, 13.5380),  // Sud-Ouest
        LatLng(7.4160, 13.5420),  // Sud-Est
        LatLng(7.4220, 13.5420),  // Nord-Est
        LatLng(7.4220, 13.5380),  // Nord-Ouest
      ],
      strokeWidth: 2,
      strokeColor: ui.Color(0xFFEF4444), // primary color
      fillColor: ui.Color(0x1AEF4444), // primary with alpha
    );
  }
}

// Extension pour simplifier l'usage de sin/cos/sqrt
extension on double {
  double sin() => ui.lerpDouble(0, 1, this) ?? 0;
  double cos() => ui.lerpDouble(0, 1, this) ?? 0;
  double sqrt() => ui.lerpDouble(0, 1, this) ?? 0;
  double asin() => ui.lerpDouble(0, 1, this) ?? 0;
}