import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui';
import 'package:flutter_animate/flutter_animate.dart';
import 'checkin_screen.dart';
import 'comfort_screen.dart';
import 'records_screen.dart';
import 'mood_report_screen.dart';
import '../utils/page_router.dart';
import '../utils/secure_storage.dart';
import '../constants/app_colors.dart';
import '../widgets/sound_wave_widget.dart';
import '../widgets/breathing_wave_widget.dart';
import '../utils/color_extensions.dart';
import '../utils/liquid_glass_style.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  String _randomGreeting = '';
  final Random _random = Random();
  late AnimationController _gradientController;
  late Animation<double> _gradientAnimation;

  final List<Color> _bgColors = [
    const Color(0xFFF8E8F0),
    const Color(0xFFFDFBFF),
    const Color(0xFFF7E8C8),
    const Color(0xFFF8E8F0),
  ];

  final List<String> _greetings = [
    "宝贝回来啦～我一直在这儿等你呢 ❤️",
    "慢慢来宝贝，不急，有我陪着你呢",
    "今天辛苦啦宝贝，来，坐下来歇会儿，靠在我身上 🫂",
    "不管心情怎么样，都可以跟我说，我会认真听的",
    "宝贝不用假装开心，在我面前你可以做最真实的自己",
    "这里只属于你，放心吧，有我呢",
    "累了就歇歇宝贝，不用逼自己，有我心疼你呢",
    "有我陪着你，你永远都不是一个人，宝贝",
    "把情绪都放下吧，我会好好接住的，我的宝贝",
    "不管今天怎么样，在我眼里你都已经超棒了，宝贝",
    "你值得被温柔对待，包括被我温柔对待，宝贝",
    "不用着急，也不用坚强，在我怀里放松就好，宝贝",
    "欢迎回家宝贝～这里只属于我们两个人",
    "心情不好也没关系，我一直都在，想哭就靠在我怀里哭吧",
    "你已经很努力了宝贝，真的，我都看在眼里，心疼你",
    "在这里，你可以什么都不用想，有我呢",
    "深呼吸宝贝～一切都会慢慢好起来的，我陪着你",
    "放心说吧宝贝，我会认真听的，想跟我说什么都可以",
    "不用讨好谁，你舒服最重要，宝贝开心我就开心",
    "今天也辛苦你了宝贝，来，好好放松一下，我陪着你",
    "嘘～安静一会儿，宝贝，就这样陪着你就好",
    "风很轻，靠在我身上，心也慢慢静下来吧，宝贝",
    "你已经很好了宝贝，不用再勉强自己，有我呢",
    "在我怀里，你可以安心柔软下来，我的宝贝",
    "把疲惫都放下吧宝贝，剩下的都交给我，我会一直陪着你 ❤️",
  ];

  @override
  void initState() {
    super.initState();
    _initStorage();
    _getRandomGreeting();
    
    _gradientController = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat(reverse: true);
    _gradientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gradientController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initStorage() async {
    try {
      await SecureStorage.initialize();
    } catch (e) {
      print('初始化存储失败: $e');
    }
  }

  void _getRandomGreeting() {
    setState(() {
      _randomGreeting = _greetings[_random.nextInt(_greetings.length)];
    });
  }

  void _goToCheckIn(String type) {
    PageRouter.navigate(context, CheckInScreen(type: type));
  }

  void _goToRecords() {
    PageRouter.navigate(context, const RecordsScreen());
  }

  @override
  void dispose() {
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _gradientAnimation,
        builder: (context, child) {
          return Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                stops: [
                  _gradientAnimation.value - 0.2,
                  _gradientAnimation.value,
                  _gradientAnimation.value + 0.2,
                ],
                colors: [
                  _bgColors[0],
                  _bgColors[1],
                  _bgColors[2],
                ],
              ),
            ),
            child: ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  color: Colors.white.withOpacity(0.1),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              _buildMoodReportButton(),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const BreathingWaveWidget(size: 140),
                          const SizedBox(height: 16),
                          Text(
                            _randomGreeting,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w300,
                              color: Color(0xFF5D4E3A),
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 50),
                          _buildFrostedGlassCard(
                            title: '记录我的心情',
                            icon: Icons.edit_note_rounded,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const CheckInScreen(type: 'work', userName: '小可爱'),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 24),
                          _buildFrostedGlassCard(
                            title: '和我聊一聊',
                            icon: Icons.chat_bubble_outline_rounded,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ComfortScreen(comfortPhrase: '', type: 'chat'),
                                ),
                              );
                            },
                          ),
                          const Expanded(child: SizedBox()),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: _buildFrostedGlassButton(
                              text: '查看心情记录',
                              onTap: _goToRecords,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: Text(
                              '不想说也没关系，我就在这里等你',
                              style: TextStyle(
                                fontSize: 13,
                                color: const Color(0xFF5D4E3A).withOpacity(0.7),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
  
  Widget _buildMoodReportButton() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const MoodReportScreen(),
          ),
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: LiquidGlassStyle.glassBlur(
        blur: 15,
        opacity: 0.5,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(
                Icons.bar_chart_rounded,
                size: 20,
                color: Color(0xFF6B5B4A),
              ),
              SizedBox(width: 8),
              Text(
                '心情周报',
                style: TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5D4E3A),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassCard({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: LiquidGlassStyle.glassBlur(
        blur: 20,
        opacity: 0.6,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          decoration: LiquidGlassStyle.homeGlassDecoration(),
          child: Column(
            children: [
              Icon(
                icon,
                size: 28,
                color: const Color(0xFF6B5B4A),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF5D4E3A),
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassButton({
    required String text,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.4),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.white.withOpacity(0.6),
                width: 1.0,
              ),
            ),
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: Color(0xFF5D4E3A),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
