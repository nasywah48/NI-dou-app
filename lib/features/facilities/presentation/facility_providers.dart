import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/features/facilities/data/facility_repository.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';

const _dir = 'assets/images/facilities/';

String facilityImagePath(String image) => '$_dir$image';

final facilityRepositoryProvider = Provider<FacilityRepository>(
  (ref) => FirestoreFacilityRepository(FirebaseFirestore.instance),
);

final facilitiesProvider = StreamProvider.autoDispose<List<Facility>>(
  (ref) => ref.watch(facilityRepositoryProvider).watch(),
);

/// Daftar foto di assets/images/facilities/, dibaca otomatis.
final facilityImagesProvider = FutureProvider<List<String>>((ref) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  return [
    for (final a in manifest.listAssets())
      if (a.startsWith(_dir)) a.substring(_dir.length),
  ]..sort();
});