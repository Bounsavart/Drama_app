import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dharma/Models/dharma_model.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/score_notifications.dart';

class DharmaReadScreen extends StatefulWidget {
  final DharmaTextModel dharma;
  const DharmaReadScreen({super.key, required this.dharma});

  @override
  State<DharmaReadScreen> createState() => _DharmaReadScreenState();
}

class _DharmaReadScreenState extends State<DharmaReadScreen> {
  final _scrollController = ScrollController();
  final _scoreService = ScoreService();
  bool _rewarded = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_checkReadCompletion);
  }

  Future<void> _checkReadCompletion() async {
    if (_rewarded || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent == 0 || position.pixels < position.maxScrollExtent - 24) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _rewarded = true;
    try {
      // Completing a chapter earns both the chapter and 100% completion rewards.
      final update = await _scoreService.addPoints(user.uid, 70);
      if (mounted) ScoreNotifications.show(context, update, activity: 'Chapter completed');
    } catch (error) {
      _rewarded = false;
      debugPrint('Could not award reading points: $error');
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF9F5), // สีพื้นถนอมสายตาสำหรับการอ่าน
      appBar: AppBar(
        title: Text(
          widget.dharma.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF905915),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        controller: _scrollController,
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.dharma.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A2F0A),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.dharma.subtitle,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
            const Divider(height: 32, thickness: 1.2),
            Text(
              widget.dharma.content,
              style: const TextStyle(
                fontSize: 18,
                height: 1.7, // เพิ่มระยะห่างบรรทัดให้อ่านง่ายสไตล์อีบุ๊ก
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
