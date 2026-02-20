import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../constants/emotions.dart';
import '../constants/time_period_comfort_words.dart';
import '../models/mood_record.dart';
import '../models/checkin_model.dart';
import '../utils/secure_storage.dart';
import '../utils/page_router.dart';
import 'comfort_screen.dart';
import 'records_screen.dart';

class CheckInScreen extends StatefulWidget {
  final String type;
  final String? userName;

  const CheckInScreen({super.key, required this.type, this.userName});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final TextEditingController _contentController = TextEditingController();
  final Random _random = Random();

  TimePeriod _currentPeriod = getCurrentPeriod();
  String? selectedMoodTag;

  final List<String> moodTags = [
    '超开心', '超棒', '超满足', '还不错', '平静',
    '平淡', '没什么感觉', '有点emo', '不太舒服', '略烦躁',
    '有点累', '小失落', '难过', '委屈', '焦虑'
  ];

  String get _title {
    return widget.type == 'work' ? '记录我的心情' : '和我聊一聊';
  }

  @override
  void initState() {
    super.initState();
  }

  Future<void> saveMoodRecord() async {
    if (selectedMoodTag == null) {
      return;
    }

    final moodRecord = MoodRecord(
      tag: selectedMoodTag!,
      content: _contentController.text,
      time: DateTime.now(),
      period: periodName[_currentPeriod]!,
    );

    final prefs = await SharedPreferences.getInstance();
    final String? existingRecords = prefs.getString('mood_records');
    List<MoodRecord> recordsList = [];

    if (existingRecords != null) {
      List<dynamic> jsonList = jsonDecode(existingRecords);
      recordsList = jsonList.map((e) => MoodRecord.fromJson(e)).toList();
    }

    recordsList.add(moodRecord);
    await prefs.setString(
      'mood_records',
      jsonEncode(recordsList.map((e) => e.toJson()).toList()),
    );
  }

  void showComfortDialog() async {
    if (selectedMoodTag == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("先选择一个心情标签吧～"),
          backgroundColor: Color(0xFFE5E5E5),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await saveMoodRecord();

    final comfortWord = getRandomComfortWord(selectedMoodTag ?? '平静', _currentPeriod);

    showDialog(
      context: context,
      builder: (context) => TweenAnimationBuilder(
        tween: Tween<double>(begin: 0.8, end: 1.0),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: Opacity(
              opacity: value,
              child: child,
            ),
          );
        },
        child: AlertDialog(
          backgroundColor: const Color(0xFFF7E5E4).withOpacity(0.95),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.all(20),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                comfortWord,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color(0xFF333333),
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8E8E8),
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: const Color(0xFFE8E8E8),
        elevation: 0,
        foregroundColor: const Color(0xFF333333),
      ),
      body: _buildCheckInContent(),
    );
  }

  Widget _buildCheckInContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "当前时段：",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: TimePeriod.values.map((period) {
              return _buildPeriodChip(period);
            }).toList(),
          ),
          const SizedBox(height: 20),

          const Text(
            "我的心情：",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: moodTags.map((tag) {
              return _buildMoodChip(tag);
            }).toList(),
          ),
          const SizedBox(height: 20),

          const Text(
            "想说的话：",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF333333)),
          ),
          const SizedBox(height: 8),
          _buildFrostedGlassTextField(),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildBlackSolidButton(
                text: "说给我听",
                onPressed: showComfortDialog,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildFrostedGlassButton(
                text: "查看所有心情记录",
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RecordsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(TimePeriod period) {
    final isSelected = _currentPeriod == period;
    return GestureDetector(
      onTap: () {
        setState(() => _currentPeriod = period);
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFD0D0D0).withOpacity(0.8)
                  : Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF999999).withOpacity(0.6)
                    : Colors.white.withOpacity(0.5),
                width: 1.0,
              ),
            ),
            child: Text(
              periodName[period]!,
              style: TextStyle(
                color: const Color(0xFF333333),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMoodChip(String tag) {
    final isSelected = selectedMoodTag == tag;
    return GestureDetector(
      onTap: () => setState(() => selectedMoodTag = tag),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFD0D0D0).withOpacity(0.8)
                  : Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF999999).withOpacity(0.6)
                    : Colors.white.withOpacity(0.5),
                width: 1.0,
              ),
            ),
            child: Text(
              tag,
              style: TextStyle(
                color: const Color(0xFF333333),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassTextField() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.5),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: Colors.white.withOpacity(0.7),
              width: 1.0,
            ),
          ),
          child: TextField(
            controller: _contentController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "说说${periodName[_currentPeriod]}的心情吧～",
              hintStyle: const TextStyle(color: Color(0xFF999999)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
            ),
            style: const TextStyle(color: Color(0xFF333333)),
          ),
        ),
      ),
    );
  }

  Widget _buildBlackSolidButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return Container(
      width: 200,
      height: 50,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1A1A1A),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassButton({
    required String text,
    required VoidCallback onPressed,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.6),
                width: 1.0,
              ),
            ),
            child: Text(
              text,
              style: const TextStyle(
                color: Color(0xFF333333),
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
