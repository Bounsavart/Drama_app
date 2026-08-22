import 'package:flutter/material.dart';

class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.compact = false});

  final String rank;
  final bool compact;

  static const Map<String, ({Color background, Color foreground, IconData icon})>
      _styles = {
    'Bronze':  (background: Color(0xFFCD7F32), foreground: Colors.white, icon: Icons.shield_moon_outlined),
    'Silver':  (background: Color(0xFFB0BEC5), foreground: Colors.black87, icon: Icons.shield_outlined),
    'Gold':    (background: Color(0xFFFFC107), foreground: Colors.black87, icon: Icons.workspace_premium_rounded),
    'Diamond': (background: Color(0xFF64B5F6), foreground: Colors.white,   icon: Icons.diamond_outlined),
    'Master':  (background: Color(0xFF7E57C2), foreground: Colors.white,   icon: Icons.emoji_events_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final style = _styles[rank] ?? _styles['Bronze']!;
    final double padH = compact ? 10 : 14;
    final double padV = compact ? 4 : 8;
    final double iconSize = compact ? 16 : 20;
    final double fontSize = compact ? 12 : 16;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: style.background.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: iconSize, color: style.foreground),
          const SizedBox(width: 6),
          Text(
            rank,
            style: TextStyle(
              color: style.foreground,
              fontWeight: FontWeight.bold,
              fontSize: fontSize,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}
