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

abstract class FacilityRepository {
  Stream<List<Facility>> watch();
}

class FirestoreFacilityRepository implements FacilityRepository {
  FirestoreFacilityRepository(this._db);
  final FirebaseFirestore _db;

  @override
  Stream<List<Facility>> watch() => _db.collection('facilities').orderBy('name').snapshots().map(
    (s) => s.docs.map((d) {
      final m = d.data();
      return Facility(
        id: d.id,
        name: m['name'] as String? ?? '',
        type: m['type'] as String? ?? '',
        stock: (m['stock'] as num?)?.toInt() ?? 0,
        total: (m['total'] as num?)?.toInt() ?? 0,
        icon: facilityIcons[m['icon']] ?? Icons.sports,
      );
    }).toList(),
  );
}