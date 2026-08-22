import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_dharma/Models/chant_model.dart';
import 'package:flutter_dharma/service/firestore_service.dart';

class ChantingPage extends StatefulWidget {
  const ChantingPage({super.key});

  @override
  State<ChantingPage> createState() => _ChantingPageState();
}

class _ChantingPageState extends State<ChantingPage> {
  static const _categories = ['Morning', 'Evening', 'Mantras'];
  static const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
  static const _baseScrollPixelsPerSecond = 24.0;

  final _textScrollController = ScrollController();
  final _firestoreService = FirestoreService();
  late final Future<List<ChantModel>> _chantsFuture;

  Timer? _scrollTimer;
  DateTime? _lastScrollTick;
  String _selectedCategory = _categories.first;
  double _scrollSpeed = 1.0;
  bool _isScrolling = false;

  @override
  void initState() {
    super.initState();
    _chantsFuture = _firestoreService.fetchChants();
  }

  @override
  void dispose() {
    _stopAutoScroll();
    _textScrollController.dispose();
    super.dispose();
  }

  void _changeCategory(String category) {
    if (category == _selectedCategory) return;

    _stopAutoScroll();
    setState(() => _selectedCategory = category);
    if (_textScrollController.hasClients) _textScrollController.jumpTo(0);
  }

  void _toggleAutoScroll() {
    if (_isScrolling) {
      _stopAutoScroll();
    } else {
      _startAutoScroll();
    }
  }

  void _startAutoScroll() {
    if (!_textScrollController.hasClients) return;

    final position = _textScrollController.position;
    if (position.pixels >= position.maxScrollExtent) return;

    setState(() => _isScrolling = true);
    _lastScrollTick = DateTime.now();
    _scrollTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_textScrollController.hasClients || !_isScrolling) return;

      final now = DateTime.now();
      final elapsedSeconds =
          now.difference(_lastScrollTick!).inMicroseconds /
          Duration.microsecondsPerSecond;
      _lastScrollTick = now;

      final position = _textScrollController.position;
      final nextOffset =
          position.pixels +
          (_baseScrollPixelsPerSecond * _scrollSpeed * elapsedSeconds);

      if (nextOffset >= position.maxScrollExtent) {
        _textScrollController.jumpTo(position.maxScrollExtent);
        _stopAutoScroll();
      } else {
        _textScrollController.jumpTo(nextOffset);
      }
    });
  }

  void _stopAutoScroll() {
    _scrollTimer?.cancel();
    _scrollTimer = null;
    _lastScrollTick = null;
    if (mounted && _isScrolling) setState(() => _isScrolling = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: FutureBuilder<List<ChantModel>>(
        future: _chantsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Unable to load chants.'));
          }

          final chants = snapshot.data ?? const <ChantModel>[];
          final selectedChants = chants
              .where((item) => item.category == _selectedCategory)
              .toList();
          final ChantModel? chant = selectedChants.isEmpty
              ? null
              : selectedChants.first;

          return Column(
            children: [
              // 1. Custom AppBar ตามดีไซน์รูปภาพ (ขอบโค้งมนด้านล่าง)
              _buildCustomAppBar(),

              // 2. Tab Bar
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: _buildTabBar(),
              ),

              // 3. กล่อง Card ข้อความ - ขยายเต็มความกว้างและยืดขยายตามพื้นที่/ความยาวข้อความ
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: chant == null
                      ? const Center(
                          child: Text(
                            'No chant is available in this category.',
                          ),
                        )
                      : _buildChantCard(chant),
                ),
              ),

              // 4. Player controls & Speed UI
              if (chant != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: _buildPlayerControls(chant),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: _buildSpeedButtons(),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  // Header AppBar แบบมนโค้งตามรูปภาพ
  Widget _buildCustomAppBar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 16,
        bottom: 24,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFA64B2A), // โทนสีน้ำตาลตามรูปภาพ
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Chanting',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Mantras • Recitation',
            style: TextStyle(color: Colors.white70, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTabBar() => Row(
    children: _categories
        .map(
          (category) => Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _changeCategory(category),
                child: Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: _selectedCategory == category
                        ? const Color(0xFFA64B2A)
                        : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(
                    category,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _selectedCategory == category
                          ? Colors.white
                          : Colors.grey.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ),
        )
        .toList(),
  );

  // กล่องขยายกว้างและปรับความสูงตามขนาดหน้าจอ
  Widget _buildChantCard(ChantModel chant) => Card(
    margin: EdgeInsets.zero,
    color: const Color(0xFFFFF1EB),
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(28),
      side: const BorderSide(color: Color(0xFFFFDBCB)),
    ),
    child: Container(
      width: double.infinity, // ขยายกล่องกว้างตามจอ
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            chant.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Color(0xFF5D4037),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: NotificationListener<ScrollStartNotification>(
              onNotification: (notification) {
                if (notification.dragDetails != null) _stopAutoScroll();
                return false;
              },
              child: Center(
                child: SingleChildScrollView(
                  controller: _textScrollController,
                  physics: const BouncingScrollPhysics(),
                  child: Text(
                    chant.scriptth,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      height: 1.5,
                      color: Color(0xFF333333),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            chant.scripten,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, color: Color(0xFFA64B2A)),
          ),
        ],
      ),
    ),
  );

  Widget _buildPlayerControls(ChantModel chant) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        '0:00 / ${chant.totaltime}',
        style: const TextStyle(
          color: Color(0xFFA64B2A),
          fontWeight: FontWeight.bold,
        ),
      ),
      IconButton(
        tooltip: _isScrolling ? 'Pause scrolling' : 'Start scrolling',
        onPressed: _toggleAutoScroll,
        icon: Icon(
          _isScrolling ? Icons.pause_circle_filled : Icons.play_circle_fill,
        ),
        iconSize: 52,
        color: const Color(0xFFA64B2A),
      ),
      Text(
        chant.targetcount.isEmpty ? 'x108' : 'x${chant.targetcount}',
        style: const TextStyle(
          color: Color(0xFFA64B2A),
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );

  Widget _buildSpeedButtons() => Align(
    alignment: Alignment.centerRight,
    child: PopupMenuButton<double>(
      tooltip: 'Scroll speed',
      onSelected: (speed) => setState(() => _scrollSpeed = speed),
      itemBuilder: (context) => _speeds
          .map((speed) => PopupMenuItem(value: speed, child: Text('${speed}x')))
          .toList(),
      child: Chip(
        avatar: const Icon(Icons.speed, size: 18),
        label: Text('${_scrollSpeed}x'),
      ),
    ),
  );
}
