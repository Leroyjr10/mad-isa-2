import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class CampusEvent {
  CampusEvent({
    required this.id,
    required this.title,
    required this.club,
    required this.category,
    required this.location,
    required this.description,
    required this.dateTime,
    required this.capacity,
    required this.registeredCount,
    required this.accentColorValue,
  });

  final String id;
  final String title;
  final String club;
  final String category;
  final String location;
  final String description;
  final DateTime dateTime;
  final int capacity;
  final int registeredCount;
  final int accentColorValue;

  int get seatsLeft {
    final int remaining = capacity - registeredCount;
    return remaining < 0 ? 0 : remaining;
  }

  Color get accentColor => Color(accentColorValue);

  factory CampusEvent.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final Map<String, dynamic> data = snapshot.data() ?? <String, dynamic>{};
    final Object? dateValue = data['dateTime'];
    final DateTime dateTime = dateValue is Timestamp
        ? dateValue.toDate()
        : DateTime.now().add(const Duration(days: 1));

    return CampusEvent(
      id: snapshot.id,
      title: data['title'] as String? ?? 'Untitled event',
      club: data['club'] as String? ?? 'Campus organizers',
      category: data['category'] as String? ?? 'General',
      location: data['location'] as String? ?? 'To be announced',
      description:
          data['description'] as String? ?? 'Event description coming soon.',
      dateTime: dateTime,
      capacity: (data['capacity'] as num?)?.toInt() ?? 0,
      registeredCount: (data['registeredCount'] as num?)?.toInt() ?? 0,
      accentColorValue:
          (data['accentColorValue'] as num?)?.toInt() ?? 0xFF0F766E,
    );
  }

  Map<String, dynamic> toFirestore() {
    return <String, dynamic>{
      'title': title,
      'club': club,
      'category': category,
      'location': location,
      'description': description,
      'dateTime': Timestamp.fromDate(dateTime),
      'capacity': capacity,
      'registeredCount': registeredCount,
      'accentColorValue': accentColorValue,
    };
  }
}
