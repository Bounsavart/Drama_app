// ignore: file_names
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/Models/quiz_model.dart';
import 'package:flutter_dharma/service/firestore_service.dart';
import 'package:flutter_dharma/service/user_profile_service.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/score_notifications.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

class QuizPage extends StatefulWidget {
  final int selectedLevel;
  const QuizPage({super.key, required this.selectedLevel});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  final _firestoreService = FirestoreService();
  final _userProfileService = UserProfileService();
  final _scoreService = ScoreService();
  final AudioPlayer _feedbackPlayer = AudioPlayer();
  List<QuizGameModel> _questions = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  int _scoreCount = 0; // นับจำนวนข้อที่ตอบถูก
  int? _selectedOptionIndex; // เก็บข้อที่เด็กกดเลือก
  bool _isAnswerChecked = false; // สถานะว่ากดตรวจคำตอบหรือยัง

  @override
  void initState() {
    super.initState();
    _loadQuizQuestions();
  }

  // ดึงข้อสอบจาก API ตาม Level ที่เลือกมาเล่น
  Future<void> _loadQuizQuestions() async {
    try {
      final questions = await _firestoreService.fetchQuizzes(
        widget.selectedLevel,
      );
      if (!mounted) return;
      setState(() {
        _questions = questions;
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading questions: $e");
      setState(() => _isLoading = false);
    }
  }

  // ฟังก์ชันยิง API อัปเดตเมื่อทำข้อสอบผ่านเกณฑ์
  // ignore: unused_element
  Future<void> _updateProgressOnServer(int pointsToReward) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _userProfileService.updatePoints(user.uid, pointsToReward);
      await _userProfileService.checkLevelUnlock(user.uid);
    } catch (e) {
      debugPrint('Error saving progress: $e');
    }

    /* try {
      final res = await http.get(
        Uri.parse('http://localhost:3000/user_profile'),
      );
      if (res.statusCode == 200) {
        Map<String, dynamic> profile = json.decode(res.body);

        int currentUnlocked = profile['current_unlocked_level'] ?? 1;
        int updatedLevel = nextLevel > currentUnlocked
            ? nextLevel
            : currentUnlocked;

        final updatedBody = {
          "name": profile['name'],
          "streak": profile['streak'],
          "accuracy": profile['accuracy'],
          "rank": profile['rank'],
          "total_pts": (profile['total_pts'] ?? 0) + pointsToReward,
          "current_unlocked_level": updatedLevel,
        };

        // 🛠 แก้ไขจาก //user_profile เป็น /user_profile เรียบร้อยครับ
        await http.put(
          Uri.parse('http://localhost:3000/user_profile'),
          headers: {"Content-Type": "application/json"},
          body: json.encode(updatedBody),
        );
      }
    } catch (e) {
      print("Error saving progress: $e");
    } */
  }

  void _handleOptionSelect(int index) {
    if (_isAnswerChecked) return;
    setState(() {
      _selectedOptionIndex = index;
    });
  }

  Future<void> _awardCorrectAnswer() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    final points = switch (widget.selectedLevel) {
      1 => 50,
      2 => 100,
      _ => 150,
    };
    try {
      final update = await _scoreService.addPoints(user.uid, points);
      if (mounted)
        ScoreNotifications.show(
          context,
          update,
          activity: 'Correct Level ${widget.selectedLevel} answer',
        );
    } catch (error) {
      debugPrint('Could not award quiz points: $error');
    }
  }

  void _checkAnswer() {
    if (_selectedOptionIndex == null || _isAnswerChecked) return;

    final currentQuestion = _questions[_currentIndex];
    final isCorrect = currentQuestion.options[_selectedOptionIndex!].isCorrect;

    setState(() {
      _isAnswerChecked = true;
      if (isCorrect) _scoreCount++;
    });
    _playAnswerFeedback(isCorrect);
    if (isCorrect) _awardCorrectAnswer();
  }

  Future<void> _playAnswerFeedback(bool isCorrect) async {
    try {
      if (isCorrect) {
        await _feedbackPlayer.play(
          AssetSource('sounds/freesound_community-bell-98033.mp3'),
        );
      } else {
        await SystemSound.play(SystemSoundType.alert);
      }
    } catch (error) {
      debugPrint('Unable to play answer feedback: $error');
    }
  }

  void _nextQuestion() {
    if (_currentIndex < _questions.length - 1) {
      setState(() {
        _currentIndex++;
        _selectedOptionIndex = null;
        _isAnswerChecked = false;
      });
    } else {
      _finishQuizSession();
    }
  }

  void _finishQuizSession() async {
    double accuracy = (_scoreCount / _questions.length) * 100;
    int pointsWon = _questions.fold(0, (sum, item) => sum + item.pointsReward);

    if (accuracy >= 65.0) {
      _showResultDialog(
        title: "🎉 ยินดีด้วย คุณผ่านเกณฑ์!",
        content:
            "คุณตอบถูก $_scoreCount จาก ${_questions.length} ข้อ\nได้รับแต้มสะสม +$pointsWon pts",
        isSuccess: true,
      );
    } else {
      _showResultDialog(
        title: "😢 พยายามอีกนิดนะ!",
        content:
            "ความถูกต้องของคุณคือ ${accuracy.toStringAsFixed(0)}% (เกณฑ์ขั้นต่ำคือ 65%)\nลองกลับไปทบทวนเนื้อหาแล้วมาสู้ใหมี่ครั้ง!",
        isSuccess: false,
      );
    }
  }

  void _showResultDialog({
    required String title,
    required String content,
    required bool isSuccess,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isSuccess ? Colors.green : Colors.red,
          ),
        ),
        content: Text(content, style: const TextStyle(fontSize: 16)),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context, true);
            },
            child: const Text(
              "ตกลง",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
        ],
      ),
    );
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
    if (_questions.isEmpty) {
      return const Scaffold(
        body: Center(child: Text("ไม่พบชุดคำถามในเลเวลนี้")),
      );
    }

    final currentQuestion = _questions[_currentIndex];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 1. Header สีเขียวขอบโค้งมน พร้อมคะแนนรางวัลด้านขวาตาม Mockup
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(
              top: 50,
              left: 20,
              right: 20,
              bottom: 24,
            ),
            decoration: const BoxDecoration(
              color: Color(0xFF43742c), // โทนเขียวเข้มดีไซน์หลัก
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.play_circle_fill,
                          color: Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Level ${widget.selectedLevel}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2d521d),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.star, color: Colors.amber, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${currentQuestion.pointsReward} pts',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Question ${_currentIndex + 1} of ${_questions.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (_currentIndex + 1) / _questions.length,
                    backgroundColor: const Color(0xFF2d521d),
                    color: const Color(
                      0xFF8cb83e,
                    ), // สีเขียวอ่อนของหลอด Progress
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),

          // ส่วนแสดงคำถามและรายการตัวเลือก
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  // 2. กล่องคำถามสีเขียวพาสเทลพาสใจ
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf0f7ee),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF43742c).withOpacity(0.12),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentQuestion.questionTh,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF224215),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          currentQuestion.questionEn,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF638258),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 3. แสดงรายการตัวเลือก A, B, C อิงตามฟังก์ชันด้านล่าง
                  Expanded(
                    child: ListView.builder(
                      itemCount: currentQuestion.options.length,
                      itemBuilder: (context, index) {
                        return _buildOptionCard(
                          currentQuestion.options[index],
                          index,
                        );
                      },
                    ),
                  ),

                  // 4. ปุ่มตรวจคำตอบ/ข้อถัดไป ดีไซน์สีเขียวทรงเหลี่ยมมนมน
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedOptionIndex == null
                            ? Colors.grey[400]
                            : const Color(0xFF43742c),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                      ),
                      onPressed: _selectedOptionIndex == null
                          ? null
                          : (_isAnswerChecked ? _nextQuestion : _checkAnswer),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _isAnswerChecked
                                ? (_currentIndex == _questions.length - 1
                                      ? 'ดูสรุปคะแนน'
                                      : 'Next question')
                                : 'Check Answer',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (_isAnswerChecked) ...[
                            const SizedBox(width: 8),
                            const Icon(
                              Icons.arrow_forward,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 5. แถบสรุปสถิติด้านล่างสุดตามต้นฉบับเป๊ะ ๆ
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatColumn('7', 'streak'),
                      Container(height: 20, width: 1, color: Colors.grey[300]),
                      _buildStatColumn('85%', 'accuracy'),
                      Container(height: 20, width: 1, color: Colors.grey[300]),
                      _buildStatColumn('#12', 'rank'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ฟังก์ชันวาด Option Card สไตล์มนและมีติ๊กถูกโค้ง ๆ เวลาตอบถูก/ผิด
  Widget _buildOptionCard(QuizOption option, int index) {
    bool isSelected = _selectedOptionIndex == index;
    Color borderColor = Colors.grey.shade300;
    Color bgColor = Colors.white;
    Color textColor = Colors.black87;

    if (isSelected) {
      borderColor = const Color(0xFF43742c);
    }

    if (_isAnswerChecked) {
      if (option.isCorrect) {
        borderColor = const Color(0xFF43742c);
        bgColor = const Color(0xFFeef7ed); // ไฮไลท์เขียวเมื่อถูก
        textColor = const Color(0xFF224215);
      } else if (isSelected && !option.isCorrect) {
        borderColor = Colors.red;
        bgColor = const Color(0xFFfdebe8); // ไฮไลท์แดงเมื่อผิด
        textColor = Colors.red.shade900;
      }
    }

    return GestureDetector(
      onTap: () => _handleOptionSelect(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                '${option.id}: ${option.text}',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
              ),
            ),
            if (_isAnswerChecked && option.isCorrect)
              const Icon(Icons.check_circle, color: Color(0xFF43742c), size: 20)
            else if (_isAnswerChecked && isSelected && !option.isCorrect)
              const Icon(Icons.cancel, color: Colors.red, size: 20),
          ],
        ),
      ),
    );
  }

  // วิดเจ็ตช่วยวาดคอลัมน์สถิติด้านล่าง
  Widget _buildStatColumn(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  @override
  void dispose() {
    _feedbackPlayer.dispose();
    super.dispose();
  }
}
