import 'package:cloud_firestore/cloud_firestore.dart';

/// The result of a points or daily-streak update.
class ScoreUpdate {
  const ScoreUpdate({
    required this.pointsAdded,
    required this.totalPoints,
    required this.previousLevel,
    required this.currentLevel,
    required this.streak,
    this.streakBonus = 0,
  });

  final int pointsAdded;
  final int totalPoints;
  final int previousLevel;
  final int currentLevel;
  final int streak;
  final int streakBonus;

  bool get unlockedNewLevel => currentLevel > previousLevel;
}

/// Central, transaction-safe scoring for documents in `user_profile`.
class ScoreService {
  ScoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _firestore.collection('user_profile').doc(uid);

  /// Adds [pts], recalculates rank, and unlocks every eligible level atomically.
  Future<ScoreUpdate> addPoints(String uid, int pts) async {
    if (pts <= 0) {
      throw ArgumentError.value(pts, 'pts', 'Points must be greater than zero.');
    }

    final reference = _profile(uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('No profile exists for this user.');

      final data = snapshot.data()!;
      final oldPoints = (data['total_pts'] as num?)?.toInt() ?? 0;
      final oldLevel = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
      final totalPoints = oldPoints + pts;
      final currentLevel = _levelForPoints(totalPoints);
      transaction.update(reference, {
        'total_pts': totalPoints,
        'rank': getRank(totalPoints),
        'current_unlocked_level': currentLevel > oldLevel ? currentLevel : oldLevel,
      });
      return ScoreUpdate(
        pointsAdded: pts,
        totalPoints: totalPoints,
        previousLevel: oldLevel,
        currentLevel: currentLevel > oldLevel ? currentLevel : oldLevel,
        streak: (data['streak'] as num?)?.toInt() ?? 0,
      );
    });
  }

  /// Awards one daily-login reward. Reopening the app on the same day returns
  /// zero points and does not change the streak.
  Future<ScoreUpdate> checkStreak(String uid) async {
    final reference = _profile(uid);
    final today = _dateOnly(DateTime.now());
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('No profile exists for this user.');

      final data = snapshot.data()!;
      final previousDate = _asDate(data['last_opened_date']);
      final oldStreak = (data['streak'] as num?)?.toInt() ?? 0;
      final oldPoints = (data['total_pts'] as num?)?.toInt() ?? 0;
      final oldLevel = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;

      if (previousDate != null && _sameDay(previousDate, today)) {
        return ScoreUpdate(pointsAdded: 0, totalPoints: oldPoints, previousLevel: oldLevel, currentLevel: oldLevel, streak: oldStreak);
      }

      final streak = previousDate != null && _sameDay(previousDate, today.subtract(const Duration(days: 1)))
          ? oldStreak + 1
          : 1;
      var bonus = 0;
      if (streak % 30 == 0) {
        bonus = 200;
      } else if (streak % 7 == 0) {
        bonus = 50;
      }
      final pointsAdded = 5 + bonus;
      final totalPoints = oldPoints + pointsAdded;
      final level = _levelForPoints(totalPoints);
      final currentLevel = level > oldLevel ? level : oldLevel;
      transaction.update(reference, {
        'last_opened_date': Timestamp.fromDate(today),
        'streak': streak,
        'total_pts': totalPoints,
        'rank': getRank(totalPoints),
        'current_unlocked_level': currentLevel,
      });
      return ScoreUpdate(pointsAdded: pointsAdded, totalPoints: totalPoints, previousLevel: oldLevel, currentLevel: currentLevel, streak: streak, streakBonus: bonus);
    });
  }

  /// Awards the daily chanting reward once per calendar day.
  Future<ScoreUpdate> awardDailyChant(String uid) async {
    final reference = _profile(uid);
    final today = _dateOnly(DateTime.now());
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('No profile exists for this user.');
      final data = snapshot.data()!;
      final lastChant = _asDate(data['last_chant_date']);
      final points = (data['total_pts'] as num?)?.toInt() ?? 0;
      final level = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
      final streak = (data['streak'] as num?)?.toInt() ?? 0;
      if (lastChant != null && _sameDay(lastChant, today)) {
        return ScoreUpdate(pointsAdded: 0, totalPoints: points, previousLevel: level, currentLevel: level, streak: streak);
      }
      final total = points + 10;
      final eligibleLevel = _levelForPoints(total);
      final currentLevel = eligibleLevel > level ? eligibleLevel : level;
      transaction.update(reference, {'last_chant_date': Timestamp.fromDate(today), 'total_pts': total, 'rank': getRank(total), 'current_unlocked_level': currentLevel});
      return ScoreUpdate(pointsAdded: 10, totalPoints: total, previousLevel: level, currentLevel: currentLevel, streak: streak);
    });
  }

  /// Ensures the level in Firestore matches the user's current point total.
  Future<ScoreUpdate> checkLevelUnlock(String uid) async {
    final reference = _profile(uid);
    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists) throw StateError('No profile exists for this user.');
      final data = snapshot.data()!;
      final points = (data['total_pts'] as num?)?.toInt() ?? 0;
      final oldLevel = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
      final level = _levelForPoints(points);
      final currentLevel = level > oldLevel ? level : oldLevel;
      if (currentLevel != oldLevel || data['rank'] != getRank(points)) {
        transaction.update(reference, {'current_unlocked_level': currentLevel, 'rank': getRank(points)});
      }
      return ScoreUpdate(pointsAdded: 0, totalPoints: points, previousLevel: oldLevel, currentLevel: currentLevel, streak: (data['streak'] as num?)?.toInt() ?? 0);
    });
  }

  String getRank(int totalPts) {
    if (totalPts <= 500) return 'Bronze';
    if (totalPts <= 1500) return 'Silver';
    if (totalPts <= 3000) return 'Gold';
    if (totalPts <= 5000) return 'Diamond';
    return 'Master';
  }

  int _levelForPoints(int points) {
    if (points >= 3500) return 5;
    if (points >= 2000) return 4;
    if (points >= 1000) return 3;
    if (points >= 500) return 2;
    return 1;
  }

  DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);
  DateTime? _asDate(dynamic value) => value is Timestamp ? _dateOnly(value.toDate()) : value is DateTime ? _dateOnly(value) : null;
  bool _sameDay(DateTime first, DateTime second) => first.year == second.year && first.month == second.month && first.day == second.day;
}
