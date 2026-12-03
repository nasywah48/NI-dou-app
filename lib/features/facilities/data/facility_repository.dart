import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';

const facilityIcons = {
  'basketball': Icons.sports_basketball,
  'badminton': Icons.sports_tennis,
  'volleyball': Icons.sports_volleyball,
  'soccer': Icons.sports_soccer,
  'baseball': Icons.sports_baseball,
};

const facilityImages = {
  'basketball': 'assets/images/facilities/basketball.jpg',
  'badminton': 'assets/images/facilities/badminton.jpg',
  'volleyball': 'assets/images/facilities/volleyball.jpg',
  'soccer': 'assets/images/facilities/soccer.jpg',
  'baseball': 'assets/images/facilities/baseball.jpg',
};

abstract class FacilityRepository {
  Stream<List<Facility>> watch();
  Future<void> save({
    String? id,
    required String name,
    required String type,
    required String icon,
    required int stock,
    required int total,
    required String imagePath,
  });
  Future<void> delete(String id);
}

class FirestoreFacilityRepository implements FacilityRepository {
  FirestoreFacilityRepository(this._db);
  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('facilities');

  @override
  Stream<List<Facility>> watch() => _col
      .orderBy('name')
      .snapshots()
      .map(
        (s) => s.docs.map((d) {
          final m = d.data();
          return Facility(
            id: d.id,
            name: m['name'] as String? ?? '',
            type: m['type'] as String? ?? '',
            stock: (m['stock'] as num?)?.toInt() ?? 0,
            total: (m['total'] as num?)?.toInt() ?? 0,
            icon: facilityIcons[m['icon']] ?? Icons.sports,
            imagePath: m['imagePath'] as String? ?? '',
          );
        }).toList(),
      );

  @override
  Future<void> save({
    String? id,
    required String name,
    required String type,
    required String icon,
    required int stock,
    required int total,
    required String imagePath,
  }) async {
    final data = {
      'name': name,
      'type': type,
      'icon': icon,
      'stock': stock,
      'total': total,
      'imagePath': imagePath,
    };
    if (id == null) {
      await _col.add(data);
    } else {
      await _col.doc(id).set(data);
    }
  }

  @override
  Future<void> delete(String id) => _col.doc(id).delete();
}
