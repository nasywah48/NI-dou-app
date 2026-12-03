import 'package:flutter/material.dart';

class Facility {
  const Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.stock,
    required this.total,
    required this.icon,
    required this.imagePath,
  });
  final String id, name, type, imagePath;
  final int stock, total;
  final IconData icon;

  bool get available => stock > 0;
}