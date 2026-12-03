import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/features/facilities/data/facility_repository.dart';
import 'package:ni_dou_app/features/facilities/domain/facility.dart';

final facilityRepositoryProvider = Provider<FacilityRepository>(
  (ref) => FirestoreFacilityRepository(FirebaseFirestore.instance),
);

final facilitiesProvider = StreamProvider.autoDispose<List<Facility>>(
  (ref) => ref.watch(facilityRepositoryProvider).watch(),
);