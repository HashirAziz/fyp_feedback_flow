import 'package:flutter/material.dart';

class HomeMenuItem {
  final String title;
  final String? subtitle;
  final IconData icon;
  final String route;
  final Color color;
  final LinearGradient? gradient;

  const HomeMenuItem({
    required this.title,
    this.subtitle,
    required this.icon,
    required this.route,
    required this.color,
    this.gradient,
  });
}
