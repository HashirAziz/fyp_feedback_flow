import 'package:flutter/material.dart';

extension TimeOfDayExtensions on TimeOfDay {
  int get totalMinutes => hour * 60 + minute;

  String get formattedTime {
    final hourLabel = hour > 12 ? hour - 12 : hour;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hourLabel == 0 ? 12 : hourLabel;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $period';
  }
}
