// ignore: file_names
import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_dharma/Models/model.dart';
import 'package:flutter_dharma/service/firestore_service.dart';
import 'package:flutter_dharma/service/score_service.dart';
import 'package:flutter_dharma/widgets/score_notifications.dart';

class Listendharma extends StatefulWidget {
  const Listendharma({super.key});

  @override
  State<Listendharma> createState() => _ListendharmaState();
}

class _ListendharmaState extends State<Listendharma> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final _firestoreService = FirestoreService();
  final _scoreService = ScoreService();
  late final Future<List<DharmaItem>> _dharmaItems;
  late final StreamSubscription<Duration> _positionSubscription;
  late final StreamSubscription<Duration> _durationSubscription;
  late final StreamSubscription<PlayerState> _playerStateSubscription;
  late final StreamSubscription<void> _playerCompleteSubscription;

  String? _playingUrl;
  String? _playingTitle;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  bool _isPlaying = false;
  bool _trackRewarded = false;
  String _selectedCategory = 'All';
  final List<String> _categories = const ['All', 'Stress', 'Focus', 'Love'];

  @override
  void initState() {
    super.initState();
    _dharmaItems = _fetchDharmaItems();
    _positionSubscription = _audioPlayer.onPositionChanged.listen((position) {
      if (mounted) setState(() => _position = position);
    });
    _durationSubscription = _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) setState(() => _duration = duration);
    });
    _playerStateSubscription = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) setState(() => _isPlaying = state == PlayerState.playing);
    });
    _playerCompleteSubscription = _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) setState(() => _position = _duration);
      _awardCompletedTrack();
    });
  }

  Future<List<DharmaItem>> _fetchDharmaItems() => _firestoreService.fetchDharmaAudio();

  Future<void> _toggleAudio(String url, String title) async {
    if (url.isEmpty) return;
    try {
      if (_playingUrl == url) {
        if (_isPlaying) {
          await _audioPlayer.pause();
        } else {
          await _audioPlayer.resume();
        }
        return;
      }

      setState(() {
        _playingUrl = url;
        _playingTitle = title;
        _position = Duration.zero;
        _duration = Duration.zero;
        _trackRewarded = false;
      });
      await _audioPlayer.play(UrlSource(url));
    } catch (error) {
      debugPrint('Error playing audio: $error');
    }
  }

  Future<void> _awardCompletedTrack() async {
    if (_trackRewarded) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _trackRewarded = true;
    try {
      // One full track earns +15 for listening and +30 for 100% completion.
      final update = await _scoreService.addPoints(user.uid, 45);
      if (mounted) ScoreNotifications.show(context, update, activity: 'Track completed');
    } catch (error) {
      _trackRewarded = false;
      debugPrint('Could not award listening points: $error');
    }
  }

  double get _progress => _duration.inMilliseconds == 0
      ? 0
      : (_position.inMilliseconds / _duration.inMilliseconds).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          _buildHeader(),
          _buildCategoryBar(),
          Expanded(
            child: FutureBuilder<List<DharmaItem>>(
              future: _dharmaItems,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text('Unable to load teachings: ${snapshot.error}', textAlign: TextAlign.center),
                  ));
                }
                final items = (snapshot.data ?? []).where((item) =>
                    _selectedCategory == 'All' || item.category == _selectedCategory).toList();
                if (items.isEmpty) return const Center(child: Text('No teachings found.'));
                return _buildAudioList(items);
              },
            ),
          ),
          _buildMiniPlayer(),
        ],
      ),
    );
  }

  Widget _buildHeader() => Container(
    width: double.infinity,
    padding: const EdgeInsets.only(top: 60, left: 24, right: 24, bottom: 30),
    decoration: const BoxDecoration(
      color: Color(0xFF5D78FF),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
    ),
    child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Dharma teachings', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      Text('Listen • Learn • Reflect', style: TextStyle(color: Colors.white70, fontSize: 16)),
    ]),
  );

  Widget _buildCategoryBar() => SizedBox(
    height: 60,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: _categories.length,
      itemBuilder: (context, index) {
        final category = _categories[index];
        final isSelected = category == _selectedCategory;
        return GestureDetector(
          onTap: () => setState(() => _selectedCategory = category),
          child: Container(
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(horizontal: 24),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: isSelected ? const Color(0xFF62C28E) : Colors.grey[100], borderRadius: BorderRadius.circular(20)),
            child: Text(category, style: TextStyle(color: isSelected ? Colors.white : Colors.black54, fontWeight: FontWeight.bold)),
          ),
        );
      },
    ),
  );

  Widget _buildAudioList(List<DharmaItem> items) => ListView.builder(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    itemCount: items.length,
    itemBuilder: (context, index) {
      final item = items[index];
      final audioUrl = item.audioUrl;
      final isCurrentTrack = audioUrl == _playingUrl;
      return GestureDetector(
        onTap: () => _toggleAudio(audioUrl, item.title),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16), padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.blueGrey[300]!)),
          child: Row(children: [
            CircleAvatar(backgroundColor: const Color(0xFFF1F5E9), child: Icon(isCurrentTrack && _isPlaying ? Icons.pause : Icons.play_arrow, color: Colors.blue)),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              Text('${isCurrentTrack && _duration != Duration.zero ? _formatMinutes(_duration) : _formatItemDuration(item.time)} • ${item.level.isEmpty ? 'Normal' : item.level}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: isCurrentTrack ? _progress : 0, backgroundColor: Colors.grey[200], color: Colors.blue, minHeight: 4),
            ])),
          ]),
        ),
      );
    },
  );

  Widget _buildMiniPlayer() => Container(
    padding: const EdgeInsets.all(20), margin: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: const Color(0xFFF1F5E9), borderRadius: BorderRadius.circular(25)),
    child: Row(children: [
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        const Text('Now playing', style: TextStyle(color: Colors.grey, fontSize: 12)),
        Text(_playingTitle ?? 'Choose a teaching to begin', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
        if (_duration != Duration.zero) Text('${_formatMinutes(_position)} / ${_formatMinutes(_duration)}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ])),
      IconButton(
        onPressed: _playingUrl == null ? null : () => _toggleAudio(_playingUrl!, _playingTitle ?? ''),
        icon: Icon(_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.blue, size: 40),
      ),
    ]),
  );

  String _formatMinutes(Duration duration) {
    final minutes = duration.inSeconds ~/ 60;
    final seconds = duration.inSeconds % 60;
    return seconds == 0 ? '$minutes min' : '$minutes min ${seconds}s';
  }

  String _formatItemDuration(dynamic value) {
    if (value == null) return '0 min';
    final text = value.toString();
    final parts = text.split(':');
    if (parts.length == 2) return '${int.tryParse(parts.first) ?? 0} min';
    return text.contains('min') ? text : '$text min';
  }

  @override
  void dispose() {
    _positionSubscription.cancel();
    _durationSubscription.cancel();
    _playerStateSubscription.cancel();
    _playerCompleteSubscription.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }
}
