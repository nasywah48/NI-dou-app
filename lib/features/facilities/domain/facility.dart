import 'package:flutter/material.dart';

class Facility {
  const Facility({
    required this.id,
    required this.name,
    required this.type,
    required this.stock,
    required this.total,
    required this.icon,
    this.image = '',
  });
  final String id, name, type, image;
  final int stock, total;
  final IconData icon;

  bool get available => stock > 0;
}