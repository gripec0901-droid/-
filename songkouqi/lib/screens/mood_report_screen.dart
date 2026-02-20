import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/mood_record.dart';
import '../constants/app_colors.dart';

class MoodReportScreen extends StatefulWidget {
  const MoodReportScreen({super.key});

  @override
  State<MoodReportScreen> createState() => _MoodReportScreenState();
}

class _MoodReportScreenState extends State<MoodReportScreen> {
  List<MoodRecord> _weekRecords = [];
  Map<String, int> _moodCount = {};
  Map<String, int> _periodCount = {};
  String _topMood = "";
  String _topPeriod = "";
  String _emotionSummary = "";

  Future<void> loadWeekReport() async {
    final prefs = await SharedPreferences.getInstance();
    final String? existingRecords = prefs.getString('mood_records');

    if (existingRecords != null) {
      List<dynamic> jsonList = jsonDecode(existingRecords);
      List<MoodRecord> allRecords = jsonList.map((e) => MoodRecord.fromJson(e)).toList();

      final now = DateTime.now();
      final weekAgo = now.subtract(const Duration(days: 7));
      _weekRecords = allRecords.where((record) => record.time.isAfter(weekAgo)).toList();

      if (_weekRecords.isEmpty) {
        setState(() {
          _emotionSummary = "本周还没有心情记录哦～快去记录你的小情绪吧✨";
        });
        return;
      }

      _moodCount = {};
      for (var record in _weekRecords) {
        _moodCount[record.tag] = (_moodCount[record.tag] ?? 0) + 1;
      }

      _periodCount = {};
      for (var record in _weekRecords) {
        _periodCount[record.period] = (_periodCount[record.period] ?? 0) + 1;
      }

      _topMood = _moodCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;
      _topPeriod = _periodCount.entries.reduce((a, b) => a.value > b.value ? a : b).key;

      _emotionSummary = generateEmotionSummary();

      setState(() {});
    }
  }

  String generateEmotionSummary() {
    final total = _weekRecords.length;
    final positiveTags = ['超开心', '超棒', '超满足', '还不错', '平静'];
    final neutralTags = ['平淡', '没什么感觉'];
    final negativeTags = ['有点emo', '不太舒服', '略烦躁', '有点累', '小失落', '难过', '委屈', '焦虑'];

    int positiveCount = 0;
    int neutralCount = 0;
    int negativeCount = 0;

    for (var entry in _moodCount.entries) {
      if (positiveTags.contains(entry.key)) {
        positiveCount += entry.value;
      } else if (neutralTags.contains(entry.key)) {
        neutralCount += entry.value;
      } else {
        negativeCount += entry.value;
      }
    }

    String summary = "";
    if (positiveCount >= total * 0.6) {
      summary = "本周的你超棒✨！有$positiveCount次开心的时刻，$negativeCount次小情绪，你的快乐是最重要的～继续保持这份好心情，未来更美好～";
    } else if (negativeCount >= total * 0.6) {
      summary = "本周的你辛苦了😘！有$negativeCount次小情绪，不过没关系，情绪就像天气，总会变好的～多给自己一点休息时间，我会一直陪着你～";
    } else {
      summary = "本周的你超真实🌟！有$positiveCount次开心，$neutralCount次平静，$negativeCount次小情绪，每一种心情都是独一无二的你～接纳自己的所有情绪，你已经做得很好了～";
    }

    summary += "\n\n你在$_topPeriod记录的心情最多，看来这是你最容易有情绪波动的时段，要好好照顾自己哦～";

    return summary;
  }

  List<PieChartSectionData> getPieChartData() {
    final colors = [
      const Color(0xFFFFB6C1),
      const Color(0xFF87CEEB),
      const Color(0xFF98FB98),
      const Color(0xFFFFE4B5),
      const Color(0xFFDDA0DD),
      const Color(0xFFF5DEB3),
      const Color(0xFFE6E6FA),
      const Color(0xFFFFA07A),
      const Color(0xFF20B2AA),
      const Color(0xFFFF6347),
      const Color(0xFFBA55D3),
      const Color(0xFFFFD700),
      const Color(0xFFDC143C),
      const Color(0xFF00CED1),
      const Color(0xFFFF8C00),
    ];

    int colorIndex = 0;
    return _moodCount.entries.map((entry) {
      final color = colors[colorIndex % colors.length];
      colorIndex++;
      return PieChartSectionData(
        color: color.withOpacity(0.7),
        value: entry.value.toDouble(),
        title: entry.key,
        titleStyle: const TextStyle(fontSize: 10, color: Color(0xFF333333)),
        radius: 50,
        showTitle: entry.value > 0,
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    loadWeekReport();
  }

  @override
  Widget build(BuildContext context) {
    final weekStart = DateFormat('MM-dd').format(DateTime.now().subtract(const Duration(days: 7)));
    final weekEnd = DateFormat('MM-dd').format(DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFFF9F6F2),
      appBar: AppBar(
        title: const Text("我的心情周报"),
        backgroundColor: const Color(0xFFF9F6F2).withOpacity(0.9),
        elevation: 0,
        foregroundColor: const Color(0xFF333333),
      ),
      body: _weekRecords.isEmpty
          ? const Center(
              child: Text(
                "本周还没有心情记录哦～\n快去记录你的小情绪吧✨",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF666666), fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "$weekStart - $weekEnd",
                    style: const TextStyle(
                      color: Color(0xFF999999),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "我的一周心情总结",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF333333),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5EADF).withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          "本周心情分布",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          height: 200,
                          child: PieChart(
                            PieChartData(
                              sections: getPieChartData(),
                              centerSpaceRadius: 40,
                              sectionsSpace: 2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: _moodCount.entries.map((entry) {
                            return Text(
                              "${entry.key}：${entry.value}次",
                              style: const TextStyle(fontSize: 14),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE2EFEA).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "我的情绪时段",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          "本周你在$_topPeriod记录的心情最多（${_periodCount[_topPeriod]}次），这是你最容易有情绪波动的时段～",
                          style: const TextStyle(fontSize: 15, color: Color(0xFF333333), height: 1.4),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7E5E4).withOpacity(0.7),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "我的情绪小结",
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _emotionSummary,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Color(0xFF333333),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
