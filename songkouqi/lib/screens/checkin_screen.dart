import 'dart:math';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants/emotions.dart';
import '../constants/app_colors.dart';
import '../constants/time_period_comfort_words.dart';
import '../models/mood_record.dart';
import '../models/checkin_model.dart';
import '../utils/secure_storage.dart';
import '../utils/page_router.dart';
import '../services/ai_chat_service.dart';
import '../utils/liquid_glass_style.dart';
import 'comfort_screen.dart';
import 'records_screen.dart';
import 'mood_report_screen.dart';

class CheckInScreen extends StatefulWidget {
  final String type;
  final String? userName;

  const CheckInScreen({super.key, required this.type, this.userName});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> {
  final TextEditingController _contentController = TextEditingController();
  final FlutterTts _flutterTts = FlutterTts();
  final Random _random = Random();
  bool _isSpeaking = false;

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

  Color get _primaryColor {
    return widget.type == 'work' ? const Color(0xFFE1BEE7) : const Color(0xFFC8E6C9);
  }

  Color get _bgColor {
    return widget.type == 'work' ? const Color(0xFFF3E5F5) : const Color(0xFFE8F5E9);
  }

  @override
  void initState() {
    super.initState();
    if (widget.type == 'work') {
      _initTts();
    }
  }

  Future<void> _initTts() async {
    try {
      await _flutterTts.setLanguage('zh-CN');
      await _flutterTts.setSpeechRate(0.5);
      await _flutterTts.setVolume(1.0);
    } catch (e) {
      print('初始化语音失败: $e');
    }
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

    _contentController.clear();
    setState(() => selectedMoodTag = null);
  }

  void showComfortDialog() async {
    if (selectedMoodTag == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("先选择一个心情标签吧～"),
          backgroundColor: Color(0xFFF7E5E4),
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
      backgroundColor: AppColors.primaryBackground,
      appBar: AppBar(
        title: Text(_title),
        backgroundColor: Colors.white.withOpacity(0.9),
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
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
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: TimePeriod.values.map((period) {
              return ChoiceChip(
                label: Text(periodName[period]!),
                selected: _currentPeriod == period,
                onSelected: (selected) {
                  if (selected) {
                    setState(() => _currentPeriod = period);
                  }
                },
                backgroundColor: const Color(0xFFF5EADF).withOpacity(0.5),
                selectedColor: const Color(0xFFF7E5E4).withOpacity(0.7),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          const Text(
            "我的心情：",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: moodTags.map((tag) {
              return GestureDetector(
                onTap: () => setState(() => selectedMoodTag = tag),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: selectedMoodTag == tag
                        ? const Color(0xFFF7E5E4).withOpacity(0.7)
                        : const Color(0xFFF5EADF).withOpacity(0.5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: selectedMoodTag == tag
                          ? const Color(0xFFFFD700).withOpacity(0.3)
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(color: Color(0xFF333333)),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),

          const Text(
            "想说的话：",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _contentController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: "说说${periodName[_currentPeriod]}的心情吧～",
              hintStyle: const TextStyle(color: Color(0xFF999999)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: const Color(0xFFF5EADF).withOpacity(0.6),
              contentPadding: const EdgeInsets.all(16),
            ),
            style: const TextStyle(color: Color(0xFF333333)),
          ),
          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: showComfortDialog,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE2EFEA).withOpacity(0.7),
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "说给我听",
                  style: TextStyle(color: Color(0xFF333333), fontSize: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const RecordsScreen(),
                    ),
                  );
                },
                child: const Text(
                  "查看所有心情记录",
                  style: TextStyle(color: Color(0xFF666666), fontSize: 15),
                ),
              ),
              const SizedBox(width: 20),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const MoodReportScreen(),
                    ),
                  );
                },
                child: const Text(
                  "查看心情周报",
                  style: TextStyle(color: Color(0xFF666666), fontSize: 15),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
