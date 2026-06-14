import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/sensor_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/ai_service.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

class AdvisorScreen extends StatefulWidget {
  const AdvisorScreen({super.key});

  @override
  State<AdvisorScreen> createState() => _AdvisorScreenState();
}

class _AdvisorScreenState extends State<AdvisorScreen> {
  final _aiService    = AiService();
  final _inputCtrl    = TextEditingController();
  final _scrollCtrl   = ScrollController();

  final List<_ChatMessage> _messages = [];
  bool _isLoading = false;

  // Istoricul conversatiei trimis la AI
  final List<Map<String, String>> _history = [];

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    _messages.add(
      const _ChatMessage(
        text:    AppStrings.advisorWelcome,
        isUser:  false,
      ),
    );
  }

  Future<void> _sendMessage() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty || _isLoading) return;

    _inputCtrl.clear();

    setState(() {
      _messages.add(_ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });

    _scrollToBottom();

    final sensor  = context.read<SensorProvider>();
    final auth    = context.read<AuthProvider>();

    final reply = await _aiService.sendMessage(
      userMessage:         text,
      conversationHistory: _history,
      sensorData:          sensor.latestData,
      userProfile:         auth.profile,
    );

    // Actualizeaza istoricul conversatiei
    _history.add({'role': 'user',      'content': text});
    _history.add({'role': 'assistant', 'content': reply});

    setState(() {
      _messages.add(_ChatMessage(text: reply, isUser: false));
      _isLoading = false;
    });

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve:    Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.advisorTitle),
        actions: [
          // Buton clear conversatie
          IconButton(
            onPressed: () {
              setState(() {
                _messages.clear();
                _history.clear();
                _addWelcomeMessage();
              });
            },
            icon: const Icon(
              Icons.refresh_outlined,
              color: AppColors.textSecondary,
            ),
            tooltip: 'Clear conversation',
          ),
        ],
      ),
      body: Column(
        children: [
          // Context banner — arata datele senzorilor curenti
          _SensorContextBanner(),
          const Divider(height: 1),

          // Lista mesaje
          Expanded(
            child: ListView.builder(
              controller:  _scrollCtrl,
              padding:     const EdgeInsets.all(16),
              itemCount:   _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) {
                  return const _TypingIndicator();
                }
                return _messages[index];
              },
            ),
          ),

          // Sugestii rapide
          if (_messages.length == 1) _QuickSuggestions(onTap: (q) {
            _inputCtrl.text = q;
            _sendMessage();
          }),

          const Divider(height: 1),

          // Input bar
          _InputBar(
            controller: _inputCtrl,
            isLoading:  _isLoading,
            onSend:     _sendMessage,
          ),
        ],
      ),
    );
  }
}

// --- Banner cu datele senzorilor ---
class _SensorContextBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final sensor = context.watch<SensorProvider>();
    final data   = sensor.latestData;

    if (data == null) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        color:   AppColors.backgroundCard,
        child: Row(
          children: [
            const Icon(Icons.sensors_off,
                color: AppColors.textHint, size: 16),
            const SizedBox(width: 8),
            const Text(
              'No sensor data — AI will give general advice.',
              style: TextStyle(
                color:    AppColors.textHint,
                fontSize: 12,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color:   AppColors.backgroundCard,
      child: Row(
        children: [
          const Icon(Icons.sensors,
              color: AppColors.accent, size: 16),
          const SizedBox(width: 8),
          Text(
            '${data.temperature.toStringAsFixed(1)}°C  •  '
            '${data.humidity.toStringAsFixed(0)}% humidity  •  '
            'PM2.5: ${data.pm25.toStringAsFixed(1)}  •  '
            'Score: ${data.activityScore}/100',
            style: const TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

// --- Mesaj in chat ---
class _ChatMessage extends StatelessWidget {
  final String text;
  final bool   isUser;

  const _ChatMessage({
    required this.text,
    required this.isUser,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:  isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        children: [
          if (!isUser) ...[
            // AI avatar
            Container(
              width:  36,
              height: 36,
              decoration: BoxDecoration(
                color:        AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size:  18,
              ),
            ),
            const SizedBox(width: 10),
          ],

          // Message bubble
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.primary
                    : AppColors.backgroundCard,
                borderRadius: BorderRadius.only(
                  topLeft:     const Radius.circular(16),
                  topRight:    const Radius.circular(16),
                  bottomLeft:  Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4  : 16),
                ),
                border: isUser
                    ? null
                    : Border.all(
                        color: AppColors.border, width: 0.5),
              ),
              // Cu asta:
              child: isUser
                  ? Text(
                      text,
                      style: const TextStyle(
                        color:    Colors.white,
                        fontSize: 15,
                        height:   1.5,
                      ),
                    )
                  : MarkdownBody(
                      data:            text,
                      styleSheet:      MarkdownStyleSheet(
                        p:             const TextStyle(
                          color:    AppColors.textPrimary,
                          fontSize: 15,
                          height:   1.5,
                        ),
                        strong:        const TextStyle(
                          color:      AppColors.textPrimary,
                          fontSize:   15,
                          fontWeight: FontWeight.w600,
                        ),
                        em:            const TextStyle(
                          color:    AppColors.textSecondary,
                          fontSize: 15,
                        ),
                        listBullet:    const TextStyle(
                          color:    AppColors.textPrimary,
                          fontSize: 15,
                        ),
                        blockquote:    const TextStyle(
                          color:    AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
            ),
          ),

          if (isUser) const SizedBox(width: 46),
        ],
      ),
    );
  }
}

// --- Indicator de scriere AI ---
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double>   _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync:    this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width:  36,
            height: 36,
            decoration: BoxDecoration(
              color:        AppColors.primary,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.white,
              size:  18,
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color:        AppColors.backgroundCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border, width: 0.5),
            ),
            child: FadeTransition(
              opacity: _anim,
              child: const Text(
                'OutReady AI is thinking...',
                style: TextStyle(
                  color:    AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// --- Sugestii rapide ---
class _QuickSuggestions extends StatelessWidget {
  final void Function(String) onTap;
  const _QuickSuggestions({required this.onTap});

  static const _suggestions = [
    'Is it good for running today?',
    'How is the air quality?',
    'What activity do you recommend?',
    'Is it safe for children outside?',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      color:   AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick questions',
            style: TextStyle(
              color:    AppColors.textHint,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing:  8,
            runSpacing: 8,
            children: _suggestions.map((s) => GestureDetector(
              onTap: () => onTap(s),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color:        AppColors.backgroundCard,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: AppColors.border, width: 0.5),
                ),
                child: Text(
                  s,
                  style: const TextStyle(
                    color:    AppColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

// --- Input bar ---
class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final bool       isLoading;
  final VoidCallback onSend;

  const _InputBar({
    required this.controller,
    required this.isLoading,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color:   AppColors.background,
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller:  controller,
              style: const TextStyle(color: AppColors.textPrimary),
              maxLines:    null,
              decoration: const InputDecoration(
                hintText: AppStrings.advisorHint,
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: onSend,
            child: Container(
              width:  48,
              height: 48,
              decoration: BoxDecoration(
                color:        isLoading
                    ? AppColors.border
                    : AppColors.primary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isLoading ? Icons.hourglass_empty : Icons.send_rounded,
                color: Colors.white,
                size:  20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}