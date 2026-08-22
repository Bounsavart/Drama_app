import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dharma/Models/chant_model.dart';
import 'package:flutter_dharma/Models/dharma_model.dart';
import 'package:flutter_dharma/Models/model.dart';
import 'package:flutter_dharma/Models/quiz_model.dart';

/// Single access point for the app's Firestore data.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<DharmaQuoteModel?> fetchQuoteOfDay() async {
    final snapshot = await _firestore.collection('dharma_quotes').limit(1).get();
    return snapshot.docs.isEmpty ? null : DharmaQuoteModel.fromDocument(snapshot.docs.first);
  }

  Future<List<DharmaTextModel>> fetchDharmaTexts({String? category}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('dharma_texts');
    if (category != null) query = query.where('category', isEqualTo: category);
    final snapshot = await query.get();
    return snapshot.docs.map(DharmaTextModel.fromDocument).toList();
  }

  Future<List<ChantModel>> fetchChants({String? category}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('chantin');
    if (category != null) query = query.where('category', isEqualTo: category);
    final snapshot = await query.get();
    return snapshot.docs.map(ChantModel.fromDocument).toList();
  }

  Future<List<DharmaItem>> fetchDharmaAudio({String? category}) async {
    Query<Map<String, dynamic>> query = _firestore.collection('Listen');
    if (category != null) query = query.where('category', isEqualTo: category);
    final snapshot = await query.get();
    return snapshot.docs.map(DharmaItem.fromDocument).toList();
  }

  Future<List<QuizGameModel>> fetchQuizzes(int level) async {
    final snapshot = await _firestore.collection('quizzes').where('level', isEqualTo: level).get();
    final quizzes = snapshot.docs.map(QuizGameModel.fromDocument).toList();
    quizzes.sort((a, b) => a.questionNumber.compareTo(b.questionNumber));
    return quizzes;
  }

}
