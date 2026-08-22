import 'package:flutter/material.dart';
import 'package:flutter_dharma/service/score_service.dart';

/// Shared feedback for score, level, and streak updates.
class ScoreNotifications {
  static void show(BuildContext context, ScoreUpdate update, {String? activity}) {
    if (!context.mounted) return;
    if (update.pointsAdded > 0) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber),
              const SizedBox(width: 8),
              Expanded(
                child: Text('${activity ?? 'Activity completed'}: +${update.pointsAdded} pts'),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF4A855F),
          duration: const Duration(seconds: 2),
        ));
    }

    if (update.streakBonus > 0) {
      final title = update.streak >= 30
          ? '30-Day Streak Bonus!'
          : '7-Day Streak Bonus!';
      _dialog(
        context,
        title,
        'Amazing! You maintained a ${update.streak}-day streak and earned +${update.streakBonus} bonus points.',
        icon: Icons.local_fire_department_rounded,
        iconColor: Colors.deepOrange,
      );
    }

    if (update.unlockedNewLevel) {
      _dialog(
        context,
        'New Level Unlocked!',
        'Congratulations — you reached Level ${update.currentLevel}.',
        icon: Icons.lock_open_rounded,
        iconColor: const Color(0xFF4A855F),
      );
    }
  }

  static void _dialog(
    BuildContext context,
    String title,
    String message, {
    IconData? icon,
    Color? iconColor,
  }) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            if (icon != null) ...[
              Icon(icon, color: iconColor ?? const Color(0xFF4A855F), size: 28),
              const SizedBox(width: 10),
            ],
            Expanded(child: Text(title)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Great!'),
          ),
        ],
      ),
    );
  }
}
