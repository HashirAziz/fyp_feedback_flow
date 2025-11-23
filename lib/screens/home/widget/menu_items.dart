import 'package:flutter/material.dart';

class HomeMenuItem {
  final String title;
  final IconData icon;
  final String route;
  final Color color;
  final Gradient gradient;

  HomeMenuItem({
    required this.title,
    required this.icon,
    required this.route,
    required this.color,
    required this.gradient,
  });
}
