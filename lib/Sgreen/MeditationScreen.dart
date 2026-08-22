// ignore: file_names
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/pages/LevelSelectionPage.dart';
import 'package:flutter_dharma/service/user_profile_service.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/score_notifications.dart';
import 'package:flutter_dharma/Sgreen/MeditationBody.dart';
import 'package:flutter_dharma/pages/Read_Page.dart';
import 'package:flutter_dharma/pages/chanting_page.dart';
import 'package:flutter_dharma/pages/ListenDharma.dart';
import 'package:flutter_dharma/pages/ProfilePage.dart';
import 'package:flutter_dharma/pages/leaderboard_page.dart';

class MeditationScreen extends StatefulWidget {
  const MeditationScreen({
    super.key,
    required this.isDarkMode,
    required this.onThemeChanged,
  });

  final bool isDarkMode;
  final ValueChanged<bool> onThemeChanged;

  @override
  State<MeditationScreen> createState() => _MeditationScreenState();
}

class _MeditationScreenState extends State<MeditationScreen> {
  final _userProfileService = UserProfileService();
  final _scoreService = ScoreService();
  int _selectedIndex = 0;
  // ignore: unused_field
  int _currentUnlockedLevel = 1; // 👈 ตัวแปรเก็บเลเวลล่าสุดที่ดึงจากหลังบ้าน
  bool _isLoadingLevel = false;

  @override
  void initState() {
    super.initState();
    _bootstrap(); // โหลดเลเวล + ให้แต้ม daily login ตั้งแต่เปิดแอปครั้งแรก
  }

  Future<void> _bootstrap() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    // Make sure the profile doc exists before ScoreService transactions touch it.
    try {
      await _userProfileService.ensureProfile(
        uid: user.uid,
        email: user.email ?? '',
        name: user.displayName ?? 'Dharma learner',
        photoUrl: user.photoURL,
      );
    } catch (error) {
      debugPrint('Could not ensure profile: $error');
    }
    await _fetchUserCurrentLevel();
    if (!mounted) return;
    await _checkDailyLogin();
  }

  // 🔄 ฟังก์ชันไปดึงเลเวลผู้ใช้ล่าสุดจาก API หลังบ้าน
  Future<void> _fetchUserCurrentLevel() async {
    setState(() => _isLoadingLevel = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;
      final profile = await _userProfileService.getUserProfile(user.uid);
      if (profile != null) {
        setState(() {
          _currentUnlockedLevel = profile.currentUnlockedLevel;
        });
      }
    } catch (e) {
      print("Error fetching level: $e");
    } finally {
      setState(() => _isLoadingLevel = false);
    }
  }

  Future<void> _checkDailyLogin() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final update = await _scoreService.checkStreak(user.uid);
      if (mounted) ScoreNotifications.show(context, update, activity: 'Daily login');
    } catch (error) {
      debugPrint('Could not update daily streak: $error');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });

    // 🎯 ถ้าผู้ใช้กดเข้ามาที่แท็บ Quiz (Index ที่ 4) ให้ดึงเลเวลใหม่ล่าสุดมาทันที
    if (index == 4) {
      _fetchUserCurrentLevel();
    }
  }

  // 🗺 ใช้ฟังก์ชันช่วยเลือกหน้าแทนอาร์เรย์แบบเก่า เพื่อส่งผ่านค่าเลเวลแบบเรียลไทม์
  Widget _buildBodyPage() {
    switch (_selectedIndex) {
      case 0:
        return Meditationbody(
          onProfilePressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProfilePage(
                isDarkMode: widget.isDarkMode,
                onThemeChanged: widget.onThemeChanged,
              ),
            ),
          ),
        );
      case 1:
        return const Listendharma();
      case 2:
        return const ChantingPage();
      case 3:
        return const ReadPage();
      case 4:
        if (_isLoadingLevel) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF4A855F)),
          );
        }
        // ✅ ส่งเลเวลปัจจุบันที่ดึงมาจาก API ไปรันคำถามจริง ไม่ล็อกเลข 1 อีกต่อไป
        return const LevelSelectionPage();
      case 5:
        return const LeaderboardPage();
      default:
        return Meditationbody(
          onProfilePressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProfilePage(
                isDarkMode: widget.isDarkMode,
                onThemeChanged: widget.onThemeChanged,
              ),
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      // เปลี่ยนจาก IndexedStack มาใช้ฟังก์ชันจัดการแบบไดนามิก
      body: _buildBodyPage(),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: const Color(0xFF4A855F),
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.self_improvement, size: 30),
            label: 'Meditate',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book, size: 30),
            label: 'Liten',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.graphic_eq, size: 30),
            label: 'Chant',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.menu_book_outlined, size: 30),
            label: 'Read',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.quiz_outlined, size: 30),
            label: 'Quiz',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard_outlined, size: 30),
            label: 'Rank',
          ),
        ],
      ),
    );
  }
}
