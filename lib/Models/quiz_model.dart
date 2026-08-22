import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileModel {
  final String uid;
  final String email;
  final String name;
  final String? photoUrl;
  final int streak, accuracy, totalPts, currentUnlockedLevel;
  final String rank;
  UserProfileModel({required this.uid, required this.email, required this.name, required this.photoUrl, required this.streak, required this.accuracy, required this.rank, required this.totalPts, required this.currentUnlockedLevel});
  factory UserProfileModel.fromJson(Map<String, dynamic> json) => UserProfileModel(uid: json['uid']?.toString() ?? '', email: json['email']?.toString() ?? '', name: json['name']?.toString() ?? '', photoUrl: json['photoUrl']?.toString(), streak: (json['streak'] as num?)?.toInt() ?? 0, accuracy: (json['accuracy'] as num?)?.toInt() ?? 0, rank: json['rank']?.toString() ?? 'Bronze', totalPts: (json['total_pts'] as num?)?.toInt() ?? 0, currentUnlockedLevel: (json['current_unlocked_level'] as num?)?.toInt() ?? 1);
  factory UserProfileModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) => UserProfileModel.fromJson(document.data() ?? {});
}

class QuizGameModel {
  final String id, questionTh, questionEn; final int level, questionNumber, totalQuestions, pointsReward; final List<QuizOption> options;
  QuizGameModel({required this.id, required this.level, required this.questionNumber, required this.totalQuestions, required this.pointsReward, required this.questionTh, required this.questionEn, required this.options});
  factory QuizGameModel.fromJson(Map<String, dynamic> json) => QuizGameModel(id: json['id']?.toString() ?? '', level: (json['level'] as num?)?.toInt() ?? 1, questionNumber: (json['question_number'] as num?)?.toInt() ?? 1, totalQuestions: (json['total_questions'] as num?)?.toInt() ?? 1, pointsReward: (json['points_reward'] as num?)?.toInt() ?? 0, questionTh: json['question_th']?.toString() ?? '', questionEn: json['question_en']?.toString() ?? '', options: (json['options'] as List? ?? const []).map((value) => QuizOption.fromJson(Map<String, dynamic>.from(value as Map))).toList());
  factory QuizGameModel.fromDocument(DocumentSnapshot<Map<String, dynamic>> document) => QuizGameModel.fromJson({...?document.data(), 'id': document.data()?['id'] ?? document.id});
}

class QuizOption {
  final String id, text; final bool isCorrect;
  QuizOption({required this.id, required this.text, required this.isCorrect});
  factory QuizOption.fromJson(Map<String, dynamic> json) => QuizOption(id: json['id']?.toString() ?? '', text: json['text']?.toString() ?? '', isCorrect: json['is_correct'] as bool? ?? false);
}
