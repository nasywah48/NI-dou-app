import 'dart:typed_data';

class UserProfile {
  const UserProfile({this.name, this.photo});
  final String? name;
  final Uint8List? photo;
}