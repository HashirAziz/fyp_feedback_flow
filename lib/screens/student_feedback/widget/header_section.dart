import 'package:flutter/material.dart';

Widget buildHeaderSection() {
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(25),
    decoration: BoxDecoration(
      color: Colors.blue,
      borderRadius: BorderRadius.circular(15),
      boxShadow: [
        BoxShadow(
          color: Colors.blue.withValues(alpha: 0.3),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Image.asset(
            'assets/images/logo.png',
            height: 80,
            width: 80,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          "How's the Service Quality?",
          style: TextStyle(
            fontSize: 22,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        const Text(
          "Share your valuable feedback to help us serve you better",
          style: TextStyle(fontSize: 14, color: Colors.white, height: 1.4),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}
