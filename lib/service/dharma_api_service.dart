import 'package:flutter_dharma/Models/dharma_model.dart';
import 'package:flutter_dharma/service/firestore_service.dart';

/// Backwards-compatible name for callers that have not yet been renamed.
@Deprecated('Use FirestoreService instead.')
class DharmaApiService {
  DharmaApiService({FirestoreService? firestoreService})
      : _firestoreService = firestoreService ?? FirestoreService();

  final FirestoreService _firestoreService;

  Future<DharmaQuoteModel?> fetchQuoteOfDay() =>
      _firestoreService.fetchQuoteOfDay();

  Future<List<DharmaTextModel>> fetchDharmaTexts(String category) =>
      _firestoreService.fetchDharmaTexts(category: category);
}
