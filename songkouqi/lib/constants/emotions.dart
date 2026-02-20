import 'package:flutter/material.dart';

class Emotions {
  static const List<String> work = [
    'anxious',
    'tired',
    'frustrated',
    'numb',
    'calm',
  ];

  static const List<String> offwork = [
    'relaxed',
    'relieved',
    'stillTired',
    'happy',
    'neutral',
  ];

  static const Map<String, String> labels = {
    'tired': '疲惫',
    'anxious': '焦虑',
    'frustrated': '烦躁',
    'numb': '麻木',
    'calm': '平静',
    'relaxed': '轻松',
    'relieved': '解压',
    'stillTired': '仍累',
    'happy': '开心',
    'neutral': '无感',
  };

  static const Map<String, Color> colors = {
    'tired': Color(0xFF9CA3AF),
    'anxious': Color(0xFFFBBF24),
    'frustrated': Color(0xFFEF4444),
    'numb': Color(0xFF6B7280),
    'calm': Color(0xFF34D399),
    'relaxed': Color(0xFF10B981),
    'relieved': Color(0xFF3B82F6),
    'stillTired': Color(0xFF9CA3AF),
    'happy': Color(0xFFF59E0B),
    'neutral': Color(0xFF6B7280),
  };
}
