// ignore: file_names
import 'package:flutter/material.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';

class Meditationbody extends StatefulWidget {
  const Meditationbody({super.key, required this.onProfilePressed});

  final VoidCallback onProfilePressed;

  @override
  State<Meditationbody> createState() => _MeditationbodyState();
}

class _MeditationbodyState extends State<Meditationbody> {
  Timer? _timer;
  int _remainingSeconds = 900;
  bool _isRunning = false;
  final AudioPlayer _player = AudioPlayer();

  String _formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int remainingSecs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSecs.toString().padLeft(2, '0')}';
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      _isRunning = true;
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_remainingSeconds > 0) {
            _remainingSeconds--;
          } else {
            _timer?.cancel();
            _isRunning = false;
            _stopAndAlarm();
            _showFinishedDialog();
          }
        });
      });
    }
  }

  void _stopAndAlarm() async {
    await _player.play(
      AssetSource("sounds/freesound_community-bell-98033.mp3"),
    );
  }

  void _showFinishedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Succeed!"),
        content: const Text(
          "Operation was completed",
          style: TextStyle(fontSize: 17),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Accept",
              style: TextStyle(
                color: Colors.green,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ใช้ Column แทน Scaffold เพื่อให้เป็นส่วนประกอบของหน้าหลัก
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            const SizedBox(height: 40),
            // --- ส่วน Header จับเวลา ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF4A855F),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Good morning ✨",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Profile',
                        onPressed: widget.onProfilePressed,
                        icon: const CircleAvatar(
                        backgroundColor: Color(0xFF6BA37E),
                        child: Icon(Icons.person_outline, color: Colors.white),
                      ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: const Color(0xFF6BA37E),
                        width: 8,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _formatTime(_remainingSeconds),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Focus session",
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            // --- ปุ่มเลือกเวลา ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimeBtn(1),
                _buildTimeBtn(10),
                _buildTimeBtn(30),
              ],
            ),
            const SizedBox(height: 30),
            // --- ปุ่ม Start ---
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _toggleTimer,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isRunning
                      ? Colors.redAccent
                      : const Color(0xFF62C28E),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  _isRunning ? "Stop session" : "Start session",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // --- Streak Card ---
            _buildStreakCard(),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeBtn(int mins) {
    bool isSelected = _remainingSeconds == mins * 60;
    return GestureDetector(
      onTap: () => setState(() {
        if (!_isRunning) _remainingSeconds = mins * 60;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF62C28E) : const Color(0xFFF1F5E9),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          "$mins min",
          style: TextStyle(color: isSelected ? Colors.white : Colors.black54),
        ),
      ),
    );
  }

  Widget _buildStreakCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5E9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Row(
        children: [
          Icon(Icons.access_time, color: Colors.grey),
          SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today's streak",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text("20 days in a row", style: TextStyle(color: Colors.grey)),
            ],
          ),
          Spacer(),
          Text("🔥", style: TextStyle(fontSize: 24)),
        ],
      ),
    );
  }
}
