import 'package:flutter/material.dart';
import 'package:flutter_dharma/Models/dharma_model.dart';
import 'package:flutter_dharma/Sgreen/Read_sgreen.dart';
import 'package:flutter_dharma/service/firestore_service.dart';

class ReadPage extends StatefulWidget {
  const ReadPage({super.key});

  @override
  State<ReadPage> createState() => _ReadPageState();
}

class _ReadPageState extends State<ReadPage> {
  final _firestoreService = FirestoreService();
  String _activeTab = 'Quote of day';

  /* Future<DharmaQuoteModel?> _fetchQuote() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/dharma_quotes'),
      );
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        if (data.isNotEmpty) return DharmaQuoteModel.fromJson(data.first);
      }
    } catch (_) {}
    return null;
  }

  Future<List<DharmaTextModel>> _fetchTexts() async {
    try {
      final response = await http.get(
        Uri.parse('http://localhost:3000/dharma_texts'),
      );
      if (response.statusCode == 200) {
        List data = json.decode(response.body);
        return data.map((item) => DharmaTextModel.fromJson(item)).toList();
      }
    } catch (_) {}
    return [];
  } */

  Future<DharmaQuoteModel?> _fetchQuote() => _firestoreService.fetchQuoteOfDay();
  Future<List<DharmaTextModel>> _fetchTexts() => _firestoreService.fetchDharmaTexts();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            // Header ส่วนหัวดีไซน์สีน้ำตาลส้มอมเหลืองตามภาพ
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                top: 60,
                bottom: 24,
                left: 24,
                right: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFF905915),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dharma texts',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Scripture · Suttas',
                    style: TextStyle(
                      color: Colors.orangeAccent,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildTabs(),
            Expanded(
              child: _activeTab == 'Quote of day'
                  ? _buildHomeView()
                  : const Center(child: Text('หมวดหมู่อื่น ๆ')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabs() {
    final tabs = ['Quote of day', 'Suttas', 'Stories'];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: tabs.map((tab) {
          final isSelected = _activeTab == tab;
          return GestureDetector(
            onTap: () => setState(() => _activeTab = tab),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF70430E)
                    : const Color(0xFFF4F3ED),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                tab,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[700],
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildHomeView() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          // 1. Quote Card
          FutureBuilder<DharmaQuoteModel?>(
            future: _fetchQuote(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox(height: 20);
              final quote = snapshot.data!;
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4DF),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFFFFE3B3),
                    width: 1.5,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote.tag,
                      style: const TextStyle(
                        color: Color(0xFF905915),
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '"${quote.content}"',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '— ${quote.author}',
                      style: const TextStyle(
                        color: Color(0xFF70430E),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // 2. ลิสต์การ์ดสวดมนต์ (เช่น Dhammapada, Heart Sutra)
          FutureBuilder<List<DharmaTextModel>>(
            future: _fetchTexts(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = snapshot.data ?? [];
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final isGreen = item.iconType == 'green';

                  return GestureDetector(
                    // สั่งเมื่อคลิกให้เปิดหน้าใหม่พร้อมส่งก้อน Model ไปอ่านเนื้อหาเต็ม
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DharmaReadScreen(dharma: item),
                        ),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: Colors.grey.shade200,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: isGreen
                                  ? const Color(0xFFECF5EC)
                                  : const Color(0xFFF2EFFF),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              Icons.notes_rounded,
                              color: isGreen
                                  ? Colors.green[700]
                                  : Colors.deepPurple,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.black,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.subtitle,
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 13,
                                  ),
                                ),
                                if (item.progress > 0) ...[
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: item.progress,
                                      backgroundColor: Colors.grey[200],
                                      color: const Color(0xFF70430E),
                                      minHeight: 5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

// ==========================================
// 3. READ SCREEN UI (หน้ารายละเอียดเมื่อกดเข้ามาอ่าน)
// ==========================================
