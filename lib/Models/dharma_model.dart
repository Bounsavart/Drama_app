import 'package:cloud_firestore/cloud_firestore.dart';

class DharmaQuoteModel {
  final String tag;
  final String content;
  final String author;

  DharmaQuoteModel({required this.tag, required this.content, required this.author});

  factory DharmaQuoteModel.fromJson(Map<String, dynamic> json) => DharmaQuoteModel(
        tag: json['tag']?.toString() ?? 'ข้อคิด',
        content: json['content']?.toString() ?? '',
        author: json['author']?.toString() ?? '',
      );

  factory DharmaQuoteModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) =>
      DharmaQuoteModel.fromJson(document.data() ?? {});
}

class DharmaTextModel {
  final String id;
  final String title;
  final String subtitle;
  final String iconType;
  final double progress;
  final String estimatedReadTime;
  final String content;

  DharmaTextModel({required this.id, required this.title, required this.subtitle, required this.iconType, required this.progress, required this.estimatedReadTime, required this.content});

  factory DharmaTextModel.fromJson(Map<String, dynamic> json) => DharmaTextModel(
        id: json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? '',
        subtitle: json['subtitle']?.toString() ?? '',
        iconType: json['iconType']?.toString() ?? 'green',
        progress: (json['progress'] as num?)?.toDouble() ?? 0.0,
        estimatedReadTime: json['estimatedReadTime']?.toString() ?? '',
        content: json['content']?.toString() ?? 'ไม่มีเนื้อหา',
      );

  factory DharmaTextModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) =>
      DharmaTextModel.fromJson({...?document.data(), 'id': document.data()?['id'] ?? document.id});
}
