import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/rank_badge.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _isLoggingOut = false;
  late bool _isDarkMode;
  final _scoreService = ScoreService();

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.isDarkMode;
  }

  Future<void> _logout() async {
    setState(() => _isLoggingOut = true);
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Unable to log out: $error')));
        setState(() => _isLoggingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view your profile.')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('user_profile')
            .doc(user.uid)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!.data() ?? {};
          final points = (data['total_pts'] as num?)?.toInt() ?? 0;
          final streak = (data['streak'] as num?)?.toInt() ?? 0;
          final level = (data['current_unlocked_level'] as num?)?.toInt() ?? 1;
          final rank = _scoreService.getRank(points);
          final next = _nextThreshold(level);
          final progress = next == null
              ? 1.0
              : (points - _levelStart(level)) / (next - _levelStart(level));

          final email = user.email ?? '';
          final displayName = email.split('@').first;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              CircleAvatar(
                radius: 42,
                backgroundImage: user.photoURL == null
                    ? null
                    : NetworkImage(user.photoURL!),
                child: user.photoURL == null
                    ? const Icon(Icons.person, size: 48)
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                displayName,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text(user.email ?? '', textAlign: TextAlign.center),
              const SizedBox(height: 20),
              Center(child: RankBadge(rank: rank)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _stat(Icons.stars_rounded, '$points', 'Total points'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _stat(
                      Icons.local_fire_department_rounded,
                      '$streak',
                      'Day streak',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.emoji_events_outlined,
                              color: Color(0xFF4A855F)),
                          const SizedBox(width: 8),
                          Text(
                            'Unlocked level: $level',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 17,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: progress.clamp(0.0, 1.0),
                          minHeight: 10,
                          color: const Color(0xFF4A855F),
                          backgroundColor: Colors.grey[200],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        next == null
                            ? 'All levels unlocked'
                            : '$points / $next pts to Level ${level + 1}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Dark mode'),
                  value: _isDarkMode,
                  onChanged: (value) {
                    setState(() => _isDarkMode = value);
                    widget.onThemeChanged(value);
                  },
                ),
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: _isLoggingOut ? null : _logout,
                icon: _isLoggingOut
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.logout),
                label: const Text('Log out'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stat(IconData icon, String value, String label) => Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFF4A855F)),
              const SizedBox(height: 6),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12),
              ),
            ],
          ),
        ),
      );

  int? _nextThreshold(int level) => switch (level) {
        1 => 500,
        2 => 1000,
        3 => 2000,
        4 => 3500,
        _ => null,
      };

  int _levelStart(int level) => switch (level) {
        1 => 0,
        2 => 500,
        3 => 1000,
        4 => 2000,
        _ => 3500,
      };
}
