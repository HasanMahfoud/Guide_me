import 'package:flutter/material.dart';

class CollegeServiceModel {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color primaryColor;
  final String badgeText;
  final String routeName;

  const CollegeServiceModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primaryColor,
    required this.badgeText,
    required this.routeName,
  });
}
