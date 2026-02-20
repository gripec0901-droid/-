import 'dart:convert';
import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/mood_record.dart';

class RecordsScreen extends StatefulWidget {
  const RecordsScreen({super.key});

  @override
  State<RecordsScreen> createState() => _RecordsScreenState();
}

class _RecordsScreenState extends State<RecordsScreen> {
  List<MoodRecord> _records = [];

  Future<void> loadMoodRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final String? existingRecords = prefs.getString('mood_records');

    if (existingRecords != null) {
      List<dynamic> jsonList = jsonDecode(existingRecords);
      setState(() {
        _records = jsonList.map((e) => MoodRecord.fromJson(e)).toList();
        _records.sort((a, b) => b.time.compareTo(a.time));
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadMoodRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6F2),
      appBar: AppBar(
        title: const Text("我的所有心情记录"),
        backgroundColor: const Color(0xFFF9F6F2),
        elevation: 0,
        foregroundColor: const Color(0xFF333333),
      ),
      body: _records.isEmpty
          ? const Center(
              child: Text(
                "还没有心情记录哦～\n快去记录你的小情绪吧✨",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF666666), fontSize: 16),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _records.length,
              itemBuilder: (context, index) {
                final record = _records[index];
                return _buildRecordItem(record);
              },
            ),
    );
  }

  Widget _buildRecordItem(MoodRecord record) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: Colors.white.withOpacity(0.7),
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildFrostedGlassTag(
                      "${record.period} · ${record.tag}",
                    ),
                    const Spacer(),
                    Text(
                      DateFormat('MM-dd HH:mm').format(record.time),
                      style: const TextStyle(color: Color(0xFF999999), fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  record.content,
                  style: const TextStyle(color: Color(0xFF333333), fontSize: 15, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassTag(String text) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF7E5E4).withOpacity(0.6),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: const Color(0xFFF7E5E4).withOpacity(0.8),
              width: 1.0,
            ),
          ),
          child: Text(
            text,
            style: const TextStyle(fontSize: 14, color: Color(0xFF5D4E3A)),
          ),
        ),
      ),
    );
  }
}
