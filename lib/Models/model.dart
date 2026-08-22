import 'package:cloud_firestore/cloud_firestore.dart';

class DharmaItem {
  final String id, title, audioUrl, category, time, level;
  DharmaItem({required this.id, required this.title, required this.audioUrl, required this.category, required this.time, required this.level});
  factory DharmaItem.fromJson(Map<String, dynamic> json) => DharmaItem(
    id: json['id']?.toString() ?? '', title: json['title']?.toString() ?? '', audioUrl: json['audio_url']?.toString() ?? '',
    category: json['category']?.toString() ?? '', time: json['time']?.toString() ?? '', level: json['level']?.toString() ?? '',
  );
  factory DharmaItem.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) =>
      DharmaItem.fromJson({...?document.data(), 'id': document.data()?['id'] ?? document.id});
}
