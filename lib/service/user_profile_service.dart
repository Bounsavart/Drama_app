import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_dharma/Models/quiz_model.dart';

/// Stores one profile per Firebase Authentication UID.
class UserProfileService {
  UserProfileService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _profiles =>
      _firestore.collection('user_profile');

  Future<UserProfileModel?> getUserProfile(String uid) async {
    final snapshot = await _profiles.doc(uid).get();
    return snapshot.exists ? UserProfileModel.fromDocument(snapshot) : null;
  }

  /// Creates the initial profile only if it does not already exist.
  Future<void> createProfile({
    required String uid,
    required String email,
    required String name,
    required String? photoUrl,
  }) async {
    final reference = _profiles.doc(uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) return;

      transaction.set(reference, {
        'uid': uid,
        'email': email,
        'name': name,
        'photoUrl': photoUrl,
        'total_pts': 0,
        'streak': 0,
        'accuracy': 0,
        'rank': 'Bronze',
        'current_unlocked_level': 1,
        'last_opened_date': null,
      });
    });
  }

  /// Returns the existing profile, or creates the default Level 1 profile.
  Future<UserProfileModel> ensureProfile({
    required String uid,
    required String email,
    required String name,
    required String? photoUrl,
  }) async {
    var profile = await getUserProfile(uid);
    if (profile != null) return profile;

    await createProfile(
      uid: uid,
      email: email,
      name: name,
      photoUrl: photoUrl,
    );
    profile = await getUserProfile(uid);
    if (profile == null) {
      throw StateError('The user profile could not be created.');
    }
    return profile;
  }

  /// Adds points and calculates the highest eligible unlocked level atomically.
  Future<void> updatePoints(String uid, int pts) async {
    if (pts <= 0) return;

    final reference = _profiles.doc(uid);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('No profile exists for this user.');
      }

      final data = snapshot.data()!;
      final currentPoints = (data['total_pts'] as num?)?.toInt() ?? 0;
      final currentLevel = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
      final newPoints = currentPoints + pts;
      final eligibleLevel = _levelForPoints(newPoints);

      transaction.update(reference, {
        'total_pts': newPoints,
        'current_unlocked_level': eligibleLevel > currentLevel
            ? eligibleLevel
            : currentLevel,
      });
    });
  }

  /// Re-checks a profile after a points change and returns its unlocked level.
  Future<int> checkLevelUnlock(String uid) async {
    final reference = _profiles.doc(uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) {
        throw StateError('No profile exists for this user.');
      }

      final data = snapshot.data()!;
      final points = (data['total_pts'] as num?)?.toInt() ?? 0;
      final currentLevel = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
      final eligibleLevel = _levelForPoints(points);
      final unlockedLevel = eligibleLevel > currentLevel
          ? eligibleLevel
          : currentLevel;

      if (unlockedLevel != currentLevel) {
        transaction.update(reference, {'current_unlocked_level': unlockedLevel});
      }
      return unlockedLevel;
    });
  }

  int _levelForPoints(int points) {
    if (points >= 3500) return 5;
    if (points >= 2000) return 4;
    if (points >= 1000) return 3;
    if (points >= 500) return 2;
    return 1;
  }
}
