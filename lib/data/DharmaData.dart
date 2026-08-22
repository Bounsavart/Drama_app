// ignore: file_names
import 'package:flutter/material.dart';

class DharmaData {
  // สร้างเป็น static list เพื่อให้เรียกใช้ได้เลยโดยไม่ต้องสร้าง object ใหม่
  static final List<Map<String, dynamic>> dharmaItems = [
    {
      "title": "Let go of suffering",
      "time": "12:45",
      "level": "Beginner",
      "category": "Stress",
      "progress": 0.4,
      "color": Colors.green,
    },
    {
      "title": "Mindfulness in daily life",
      "time": "8:30",
      "level": "Now playing",
      "category": "Focus",
      "progress": 0.7,
      "color": Colors.blue,
    },
    {
      "title": "The middle path",
      "time": "15:20",
      "level": "Advanced",
      "category": "Focus",
      "progress": 0.0,
      "color": Colors.orange,
    },
    {
      "title": "Metta Meditation",
      "time": "10:00",
      "level": "General",
      "category": "Focus",
      "progress": 0.2,
      "color": Colors.pink,
    },
  ];
}
