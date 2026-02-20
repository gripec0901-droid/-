

import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:ui';
import 'dart:math' as math;
import 'package:flutter_animate/flutter_animate.dart';
import '../services/ai_chat_service.dart';
import '../utils/page_router.dart';
import '../utils/secure_storage.dart';
import '../utils/color_extensions.dart';
import '../utils/liquid_glass_style.dart';
import '../widgets/sound_wave_widget.dart';

class ChatBubble {
  final String text;
  final bool isUser;

  ChatBubble({required this.text, required this.isUser});
}

class ComfortScreen extends StatefulWidget {
  final String comfortPhrase;
  final String type;

  const ComfortScreen({
    super.key,
    required this.comfortPhrase,
    required this.type,
  });

  @override
  State<ComfortScreen> createState() => _ComfortScreenState();
}

class _ComfortScreenState extends State<ComfortScreen> with SingleTickerProviderStateMixin {
  final List<ChatBubble> _messages = [];
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIChatService _aiService = AIChatService();
  final List<String> _messageQueue = [];
  bool _isProcessingQueue = false;
  bool _isTyping = false;
  bool _isLoadingHistory = true;
  late AnimationController _gradientController;
  late Animation<double> _gradientAnimation;

  final List<Color> _bgColors = [
    const Color(0xFFDCE5E9),
    const Color(0xFFF5EADF),
    const Color(0xFFE6E0E9),
    const Color(0xFFDCE5E9),
  ];

  final List<Map<String, double>> _particles = [];
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    
    _gradientController = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat(reverse: true);
    _gradientAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _gradientController, curve: Curves.easeInOut),
    );
    
    _initParticles();
    _initAndLoadHistory();
  }

  void _initParticles() {
    for (int i = 0; i < 15; i++) {
      _particles.add({
        'x': _random.nextDouble(),
        'y': _random.nextDouble(),
        'size': 2.0 + _random.nextDouble() * 3.0,
        'phase': _random.nextDouble(),
      });
    }
  }

  Future<void> _initAndLoadHistory() async {
    try {
      await SecureStorage.initialize();
    } catch (e) {
      print('初始化存储失败: $e');
    }
    await _aiService.loadMoodLogs();
    await _loadConversationHistory();
  }

  Future<void> _loadConversationHistory() async {
    try {
      final historyJson = await SecureStorage.read('conversation_history');
      if (historyJson != null && historyJson.isNotEmpty) {
        final List<dynamic> historyData = jsonDecode(historyJson);
        final List<ConversationRecord> records = historyData
            .map((json) => ConversationRecord.fromJson(json))
            .toList();
        
        _aiService.setConversationHistory(records);
        
        setState(() {
          for (var record in records) {
            _messages.add(ChatBubble(
              text: record.content,
              isUser: record.role == 'user',
            ));
          }
        });
        
        if (records.isEmpty) {
          _addAIResponse('宝贝，我在呢～你慢慢说，我认真听，有我陪着你呢 ❤️');
        }
      } else {
        _addAIResponse('宝贝，我在呢～你慢慢说，我认真听，有我陪着你呢 ❤️');
      }
    } catch (e) {
      print('加载对话历史失败: $e');
      _addAIResponse('宝贝，我在呢～你慢慢说，我认真听，有我陪着你呢 ❤️');
    } finally {
      setState(() {
        _isLoadingHistory = false;
      });
      _scrollToBottom();
    }
  }

  Future<void> _saveConversationHistory() async {
    try {
      final records = _aiService.conversationHistory;
      final historyJson = jsonEncode(records.map((r) => r.toJson()).toList());
      await SecureStorage.write('conversation_history', historyJson);
    } catch (e) {
      print('保存对话历史失败: $e');
    }
  }

  void _addAIResponse(String text) {
    setState(() {
      _messages.add(ChatBubble(text: text, isUser: false));
    });
    _scrollToBottom();
  }

  void _addUserMessage(String text) {
    setState(() {
      _messages.add(ChatBubble(text: text, isUser: true));
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _sendMessage() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;

    _textController.clear();
    _addUserMessage(text);
    _messageQueue.add(text);
    
    if (!_isProcessingQueue) {
      _processQueue();
    }
  }

  Future<void> _processQueue() async {
    if (_messageQueue.isEmpty || _isProcessingQueue) return;
    
    setState(() {
      _isProcessingQueue = true;
    });

    while (_messageQueue.isNotEmpty) {
      final text = _messageQueue.first;
      
      setState(() {
        _isTyping = true;
      });
      _scrollToBottom();
      
      try {
        final aiResponse = await _aiService.sendMessage(text);
        setState(() {
          _isTyping = false;
        });
        _addAIResponse(aiResponse);
        _saveConversationHistory();
      } catch (e) {
        print('AI请求失败: $e');
        setState(() {
          _isTyping = false;
        });
        _addAIResponse('抱歉，我暂时无法连接，请稍后再试。');
      }
      
      _messageQueue.removeAt(0);
    }
    
    if (mounted) {
      setState(() {
        _isProcessingQueue = false;
      });
    }
  }

  void _goHome() {
    PageRouter.popUntilFirst(context);
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    _gradientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('和我聊一聊', style: TextStyle(color: Color(0xFF555555))),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF666666)),
          onPressed: _goHome,
        ),
        actions: [
          const Padding(
            padding: EdgeInsets.only(right: 12),
            child: SoundWaveWidget(
              size: 32,
            ),
          ),
        ],
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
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
                  child: Stack(
                    children: [
                      _buildParticles(),
                      SafeArea(
                        child: Column(
                          children: [
                            Expanded(
                              child: _isLoadingHistory
                                  ? const Center(child: CircularProgressIndicator(color: Color(0xFF999999)))
                                  : _buildMessagesList(),
                            ),
                            _buildInputArea(),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildParticles() {
    return AnimatedBuilder(
      animation: _gradientAnimation,
      builder: (context, child) {
        return Stack(
          children: _particles.asMap().entries.map((entry) {
            final index = entry.key;
            final particle = entry.value;
            final phase = (particle['phase']! + _gradientAnimation.value) % 1.0;
            final x = particle['x']! * MediaQuery.of(context).size.width;
            final y = (particle['y']! + phase * 0.2) % 1.0 * MediaQuery.of(context).size.height;
            
            return Positioned(
              left: x,
              top: y,
              child: Opacity(
                opacity: 0.05 * (0.5 + 0.5 * math.sin(2 * math.pi * phase)),
                child: Container(
                  width: particle['size']!,
                  height: particle['size']!,
                  decoration: const BoxDecoration(
                    color: Color(0xFF999999),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMessagesList() {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20).copyWith(top: kToolbarHeight),
      itemCount: _messages.length + (_isTyping ? 1 : 0),
      itemBuilder: (context, index) {
        if (_isTyping && index == _messages.length) {
          return _buildTypingIndicator();
        }
        final message = _messages[index];
        return _buildMessageBubble(message);
      },
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: LiquidGlassStyle.glassBlur(
        blur: 10,
        opacity: 0.7,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          margin: const EdgeInsets.only(right: 80, bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: LiquidGlassStyle.comfortGlassDecoration(isPressed: false),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDot(0),
              const SizedBox(width: 4),
              _buildDot(1),
              const SizedBox(width: 4),
              _buildDot(2),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDot(int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.4, end: 1.0),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeInOut,
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.scale(
            scale: 0.8 + value * 0.2,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                color: Color(0xFF777777),
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildMessageBubble(ChatBubble message) {
    final isUser = message.isUser;
    final bgColor = isUser ? const Color(0xFFA5D6A7) : Colors.white;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            margin: EdgeInsets.only(
              left: isUser ? 80 : 0,
              right: isUser ? 0 : 80,
              bottom: 12,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            decoration: BoxDecoration(
              color: isUser ? bgColor.withOpacity(0.7) : bgColor.withOpacity(0.85),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isUser ? bgColor.withOpacity(0.5) : Colors.white.withOpacity(0.7),
                width: 1.0,
              ),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                fontSize: 16,
                height: 1.6,
                color: isUser ? const Color(0xFF2E7D32) : const Color(0xFF444444),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: _buildFrostedGlassTextField(
                controller: _textController,
                hintText: '输入想聊的内容...',
              ),
            ),
            const SizedBox(width: 12),
            _buildFrostedGlassButton(
              text: '发送',
              onPressed: _sendMessage,
              isLoading: _isProcessingQueue,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFrostedGlassTextField({
    required TextEditingController controller,
    required String hintText,
  }) {
    return LiquidGlassStyle.glassBlur(
      blur: 10,
      opacity: 0.6,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        decoration: LiquidGlassStyle.comfortGlassDecoration(isPressed: false),
        child: TextField(
          controller: controller,
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF888888)),
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 14,
            ),
          ),
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(color: Color(0xFF444444)),
        ),
      ),
    );
  }

  Widget _buildFrostedGlassButton({
    required String text,
    required VoidCallback onPressed,
    bool isLoading = false,
  }) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(6),
      child: LiquidGlassStyle.glassBlur(
        blur: 12,
        opacity: isLoading ? 0.4 : 0.5,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: LiquidGlassStyle.comfortGlassDecoration(isPressed: true),
          child: Text(
            text,
            style: const TextStyle(
              color: Color(0xFF555555),
              fontSize: 16,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

