import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/rank_badge.dart';

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  static const Color _bg = Color(0xFF24113F);
  static const Color _bgSoft = Color(0xFF321852);
  static const Color _highlight = Color(0xFFB39DDB);
  static const Color _highlightDeep = Color(0xFF7E57C2);
  static const Color _gold = Color(0xFFFFC107);
  static const Color _silver = Color(0xFFB0BEC5);
  static const Color _bronze = Color(0xFFCD7F32);

  @override
  Widget build(BuildContext context) {
    final myUid = FirebaseAuth.instance.currentUser?.uid;

    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('user_profile')
              .orderBy('total_pts', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: _highlight),
              );
            }
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load leaderboard.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70),
                  ),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return const Center(
                child: Text(
                  'No players yet — be the first!',
                  style: TextStyle(color: Colors.white70),
                ),
              );
            }

            final entries = <_LeaderEntry>[];
            for (var i = 0; i < docs.length; i++) {
              entries.add(_LeaderEntry.fromDoc(docs[i], i + 1));
            }

            final myIndex = myUid == null
                ? -1
                : entries.indexWhere((e) => e.uid == myUid);
            final me = myIndex >= 0 ? entries[myIndex] : null;

            return Column(
              children: [
                _buildHeader(),
                _buildPodium(entries),
                const SizedBox(height: 8),
                _buildPlayersHeader(),
                Expanded(child: _buildList(entries, myUid)),
                if (me != null && myIndex > 2) _buildMyPinnedRow(me),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.emoji_events_rounded, color: _gold, size: 28),
          SizedBox(width: 10),
          Text(
            'LEADERBOARD',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodium(List<_LeaderEntry> entries) {
    final first = entries.isNotEmpty ? entries[0] : null;
    final second = entries.length > 1 ? entries[1] : null;
    final third = entries.length > 2 ? entries[2] : null;

    return SizedBox(
      height: 280,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: _podiumCard(
              entry: second,
              medalColor: _silver,
              medalLabel: '#2',
              height: 200,
              avatarRadius: 32,
            ),
          ),
          Expanded(
            child: _podiumCard(
              entry: first,
              medalColor: _gold,
              medalLabel: '#1',
              height: 240,
              avatarRadius: 42,
              crown: true,
            ),
          ),
          Expanded(
            child: _podiumCard(
              entry: third,
              medalColor: _bronze,
              medalLabel: '#3',
              height: 200,
              avatarRadius: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _podiumCard({
    required _LeaderEntry? entry,
    required Color medalColor,
    required String medalLabel,
    required double height,
    required double avatarRadius,
    bool crown = false,
  }) {
    if (entry == null) {
      return SizedBox(
        height: height,
        child: const Center(
          child: Text(
            '—',
            style: TextStyle(color: Colors.white38, fontSize: 24),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (crown)
            const Padding(
              padding: EdgeInsets.only(bottom: 4),
              child: Icon(Icons.emoji_events, color: _gold, size: 32),
            ),
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [medalColor, medalColor.withOpacity(0.5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: CircleAvatar(
              radius: avatarRadius,
              backgroundColor: _bgSoft,
              backgroundImage: entry.photoUrl.isEmpty
                  ? null
                  : NetworkImage(entry.photoUrl),
              child: entry.photoUrl.isEmpty
                  ? Icon(
                      Icons.person,
                      size: avatarRadius,
                      color: Colors.white70,
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            height: height - (crown ? 130 : 100),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: _bgSoft,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: medalColor, width: 1.5),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  entry.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: crown ? 15 : 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${entry.points} pts',
                  style: TextStyle(
                    color: medalColor,
                    fontWeight: FontWeight.bold,
                    fontSize: crown ? 14 : 12,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: medalColor,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    medalLabel,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlayersHeader() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Row(
        children: [
          Icon(Icons.people_alt_rounded, color: Colors.white70, size: 18),
          SizedBox(width: 8),
          Text(
            'Players',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<_LeaderEntry> entries, String? myUid) {
    // Everyone from rank #4 downward; podium already shows top 3.
    final rest = entries.length > 3
        ? entries.sublist(3)
        : const <_LeaderEntry>[];
    if (rest.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Only the podium so far — invite friends to climb the ranks!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white54),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: rest.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final entry = rest[index];
        return _leaderTile(entry, isMe: entry.uid == myUid);
      },
    );
  }

  Widget _leaderTile(_LeaderEntry entry, {required bool isMe}) {
    final bg = isMe ? _highlight : _bgSoft;
    final textColor = isMe ? Colors.black87 : Colors.white;
    final subColor = isMe ? Colors.black54 : Colors.white70;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: isMe ? Border.all(color: _highlightDeep, width: 2) : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: _bg,
            backgroundImage: entry.photoUrl.isEmpty
                ? null
                : NetworkImage(entry.photoUrl),
            child: entry.photoUrl.isEmpty
                ? Icon(Icons.person, color: subColor)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        entry.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: _highlightDeep,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Text(
                          'YOU',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  ScoreService().getRank(entry.points),
                  style: TextStyle(color: subColor, fontSize: 11),
                ),
              ],
            ),
          ),
          Text(
            '${entry.points} pts',
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyPinnedRow(_LeaderEntry me) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _highlight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _highlightDeep, width: 2),
        boxShadow: [
          BoxShadow(
            color: _highlightDeep.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _highlightDeep,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'YOUR RANK',
              style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '#${me.rank}',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              me.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          RankBadge(rank: ScoreService().getRank(me.points), compact: true),
          const SizedBox(width: 10),
          Text(
            '${me.points} pts',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _LeaderEntry {
  const _LeaderEntry({
    required this.uid,
    required this.name,
    required this.photoUrl,
    required this.points,
    required this.rank,
  });

  final String uid;
  final String name;
  final String photoUrl;
  final int points;
  final int rank;

  factory _LeaderEntry.fromDoc(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
    int rank,
  ) {
    final data = doc.data();
    final name = (data['name'] as String?)?.trim();
    return _LeaderEntry(
      uid: (data['uid'] as String?)?.isNotEmpty == true
          ? data['uid'] as String
          : doc.id,
      name: (name == null || name.isEmpty) ? 'Unknown User' : name,
      photoUrl: (data['photoUrl'] as String?) ?? '',
      points: (data['total_pts'] as num?)?.toInt() ?? 0,
      rank: rank,
    );
  }
}
