import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/service/user_profile_service.dart';
import 'Quiz_Page.dart'; // ตรวจสอบชื่อไฟล์หน้าควิซของคุณให้ถูกต้องนะครับ

class LevelSelectionPage extends StatefulWidget {
  const LevelSelectionPage({super.key});

  @override
  State<LevelSelectionPage> createState() => _LevelSelectionPageState();
}

class _LevelSelectionPageState extends State<LevelSelectionPage> {
  final _userProfileService = UserProfileService();
  int _currentUnlockedLevel = 1;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserProgress();
  }

  // ดึงค่าเลเวลล่าสุดจากเซิร์ฟเวอร์เพื่อนำมาประเมินการเปิดล็อกปุ่มด่าน
  Future<void> _fetchUserProgress() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final profile = await _userProfileService.getUserProfile(user.uid);
      if (profile != null) {
        _currentUnlockedLevel = profile.currentUnlockedLevel;
      }
    } catch (e) {
      print("Error fetching progress: $e");
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF43742c)),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Dharma Quizzes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF43742c),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "เลือกบทเรียนธรรมะ",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF224215),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "คุณปลดล็อกถึงเลเวล: $_currentUnlockedLevel",
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: 5, // สมมุติว่าแอปเรามีทั้งหมด 5 เลเวล
                itemBuilder: (context, index) {
                  int level = index + 1;
                  // เช็คเงื่อนไขว่าเลเวลนี้ปลดล็อกหรือยัง
                  bool isUnlocked = level <= _currentUnlockedLevel;

                  return _buildLevelCard(level, isUnlocked);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLevelCard(int level, bool isUnlocked) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: isUnlocked ? const Color(0xFFf0f7ee) : Colors.grey.shade50,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 12,
          ),
          leading: CircleAvatar(
            backgroundColor: isUnlocked ? const Color(0xFF43742c) : Colors.grey,
            child: Text(
              '$level',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          title: Text(
            'ธรรมะเลเวล $level',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isUnlocked ? const Color(0xFF224215) : Colors.grey,
            ),
          ),
          subtitle: Text(
            isUnlocked
                ? 'พร้อมใจศึกษาบทเรียนนี้'
                : 'สะสมคะแนนจากเลเวลก่อนหน้าเพื่อปลดล็อก',
            style: TextStyle(
              color: isUnlocked ? const Color(0xFF638258) : Colors.grey,
            ),
          ),
          trailing: Icon(
            isUnlocked ? Icons.arrow_forward_ios : Icons.lock,
            color: isUnlocked ? const Color(0xFF43742c) : Colors.grey,
            size: 18,
          ),
          onTap: isUnlocked
              ? () async {
                  // 🚀 หากด่านเปิดอยู่ กดแล้วจะส่งเลขเลเวลนั้นข้ามไปหน้ารันควิซสีเขียวทันที
                  bool? refreshed = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => QuizPage(selectedLevel: level),
                    ),
                  );
                  // เมื่อเล่นเสร็จแล้วถอยกลับมาหน้านี้ ให้รีเฟรชข้อมูลเลเวลใหม่จาก API ทันที
                  if (refreshed == true) {
                    _fetchUserProgress();
                  }
                }
              : null, // ถ้ายังไม่ปลดล็อก จะกดปุ่มการ์ดด่านนี้ไม่ได้
        ),
      ),
    );
  }
}
