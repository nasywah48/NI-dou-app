import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:ni_dou_app/features/profile/domain/user_profile.dart';

abstract class ProfileRepository {
  Stream<UserProfile> watch();
  Future<void> save({String? name, Uint8List? photo});
}

class FirestoreProfileRepository implements ProfileRepository {
  FirestoreProfileRepository(this._db, this._uid);
  final FirebaseFirestore _db;
  final String _uid;

  @override
  Stream<UserProfile> watch() {
    if (_uid.isEmpty) return Stream.value(const UserProfile());
    return _db.collection('profile').doc(_uid).snapshots().map((snap) {
      final d = snap.data();
      if (d == null) return const UserProfile();
      return UserProfile(
        name: d['name'] as String?,
        photo: (d['bytes'] as Blob?)?.bytes,
      );
    });
  }

  @override
  Future<void> save({String? name, Uint8List? photo}) {
    if (_uid.isEmpty) throw StateError('Belum login.');
    return _db.collection('profile').doc(_uid).set({
      if (name != null) 'name': name,
      if (photo != null) 'bytes': Blob(photo),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}