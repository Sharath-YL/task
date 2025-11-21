import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF6750A4);
  static const Color secondary = Color(0xFF4DB6AC);
  static const Color accent = Color(0xFFEE6352);
  static const Color darkBg = Color(0xFF0F0F1A);
  static const Color lightBg = Color(0xFFFDF8FF);
}

class TemplateOption {
  const TemplateOption({
    required this.displayName,
    required this.value,
    required this.supportsImages,
  });

  final String displayName;
  final String value;
  final bool supportsImages;
}

class TemplateCatalog {
  TemplateCatalog._();

  static const templates = <TemplateOption>[
    TemplateOption(
      displayName: 'Bullet Essentials',
      value: 'bullet-point1',
      supportsImages: false,
    ),
    TemplateOption(
      displayName: 'Minimal Deck',
      value: 'minimal-1',
      supportsImages: true,
    ),
    TemplateOption(
      displayName: 'Corporate Pitch',
      value: 'corporate-2',
      supportsImages: true,
    ),
    TemplateOption(
      displayName: 'Classroom Slides',
      value: 'education-1',
      supportsImages: false,
    ),
    TemplateOption(
      displayName: 'Marketing Story',
      value: 'marketing-1',
      supportsImages: true,
    ),
  ];

  static TemplateOption get defaultTemplate => templates.first;
}
