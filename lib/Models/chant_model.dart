import 'package:cloud_firestore/cloud_firestore.dart';

class ChantModel {
  final String id, title, scriptth, scripten, category, totaltime, audiourl, targetcount;

  ChantModel({required this.id, required this.title, required this.scriptth, required this.scripten, required this.category, required this.totaltime, required this.targetcount, required this.audiourl});

  factory ChantModel.fromJson(Map<String, dynamic> json) => ChantModel(
        id: json['id']?.toString() ?? '', title: json['title']?.toString() ?? '',
        audiourl: (json['audiourl'] ?? json['audio_url'] ?? '').toString(),
        category: json['category']?.toString() ?? '',
        totaltime: (json['totaltime'] ?? json['time'] ?? '').toString(),
        scriptth: json['scriptth']?.toString() ?? '', scripten: json['scripten']?.toString() ?? '',
        targetcount: json['targetcount']?.toString() ?? '',
      );

  factory ChantModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) =>
      ChantModel.fromJson({...?document.data(), 'id': document.data()?['id'] ?? document.id});
}
