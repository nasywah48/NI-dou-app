import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ni_dou_app/features/auth/auth_providers.dart';
import 'package:ni_dou_app/features/profile/data/profile_repository.dart';
import 'package:ni_dou_app/features/profile/domain/user_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => FirestoreProfileRepository(
    FirebaseFirestore.instance,
    ref.watch(currentUidProvider) ?? '',
  ),
);

final profileProvider = StreamProvider.autoDispose<UserProfile>(
  (ref) => ref.watch(profileRepositoryProvider).watch(),
);

/// Nama dari profil kalau sudah diisi, kalau belum pakai nama dari email.
final displayNameProvider = Provider<String>((ref) {
  final name = ref.watch(profileProvider).asData?.value.name;
  if (name != null && name.trim().isNotEmpty) return name.trim();
  return ref.watch(studentNameProvider);
});