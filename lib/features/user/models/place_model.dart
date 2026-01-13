// lib/features/user/models/place_model.dart
import 'package:google_maps_flutter/google_maps_flutter.dart';

class Place {
  final String id;
  final String name;
  final String category;
  final String description;
  final LatLng coordinates;
  final String? building;
  final String? room;
  final int? capacity;
  final List<String> tags;
  final Map<String, String> schedule;

  Place({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.coordinates,
    this.building,
    this.room,
    this.capacity,
    this.tags = const [],
    this.schedule = const {},
  });

  factory Place.fromJson(Map<String, dynamic> json) {
    return Place(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      description: json['description'],
      coordinates: LatLng(json['latitude'], json['longitude']),
      building: json['building'],
      room: json['room'],
      capacity: json['capacity'],
      tags: List<String>.from(json['tags']),
      schedule: Map<String, String>.from(json['schedule']),
    );
  }
}