import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../config/api_config.dart';
import '../providers/auth_provider.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});
  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen>
    with TickerProviderStateMixin {
  final _messageController = TextEditingController();
  final _scrollController  = ScrollController();
  final List<Map<String, String>> _messages = [];
  bool _isLoading = false;
  late AnimationController _dotController;

  static const _bg          = Color(0xFF0D0F14);
  static const _surface     = Color(0xFF161922);
  static const _border      = Color(0xFF252A36);
  static const _accent      = Color(0xFF4F7EFF);
  static const _accentSoft  = Color(0x1A4F7EFF);
  static const _textPrimary = Color(0xFFF0F2FF);
  static const _textMuted   = Color(0xFF6B7280);
  static const _botBubble   = Color(0xFF1E2130);

  static const _baseSystemPrompt =
      'You are a helpful AI assistant for Maharashtra CET (Common Entrance Test) '
      'college admissions. Help students with: college predictions, CAP rounds, '
      'option form strategy, required documents, scholarships, cutoff trends and '
      'college comparisons. Be concise, friendly and accurate. Focus only on '
      'Maharashtra engineering admissions. If asked something unrelated, '
      'politely redirect to CET-related topics.';

  String _buildSystemPrompt() {
    final profile = context.read<AuthProvider>().userProfile;
    if (profile == null) return _baseSystemPrompt;
    final parts = <String>[_baseSystemPrompt, '\n\nStudent profile:'];
    if (profile.cetRank != null)
      parts.add('- CET Rank: ${profile.cetRank}');
    if (profile.cetPercentile != null)
      parts.add('- Percentile: ${profile.cetPercentile}');
    if (profile.category != null)
      parts.add('- Category: ${profile.category}');
    if (profile.gender != null)
      parts.add('- Gender: ${profile.gender}');
    if (profile.preferredBranches.isNotEmpty)
      parts.add('- Preferred branches: ${profile.preferredBranches.join(", ")}');
    if (profile.preferredCities.isNotEmpty)
      parts.add('- Preferred cities: ${profile.preferredCities.join(", ")}');
    parts.add('\nUse this profile to give personalised answers when relevant.');
    return parts.join('\n');
  }

  final _suggestions = [
    'What is CAP process?',
    'How to fill option form?',
    'Documents required',
    'What is TFWS quota?',
  ];

  @override
  void initState() {
    super.initState();
    _dotController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
    _messages.add({
      'role': 'assistant',
      'content':
      'Hello! 👋 I\'m your CET Admission Assistant powered by Groq AI.\n\n'
          'I can help you with:\n'
          '• College predictions & cutoffs\n'
          '• CAP round process\n'
          '• Option form strategy\n'
          '• Documents & scholarships\n\n'
          'What would you like to know?',
    });
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
    final text = _messageController.text.trim();
    if (text.isEmpty || _isLoading) return;
    setState(() {
      _messages.add({'role': 'user', 'content': text});
      _isLoading = true;
    });
    _messageController.clear();
    _scrollToBottom();
    try {
      final reply = await _callGroq();
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'assistant', 'content': reply});
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add({'role': 'assistant', 'content': '⚠️ Error: $e'});
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  Future<String> _callGroq() async {
    final key = ApiConfig.groqApiKey.trim();

    // Build messages in OpenAI format (system + conversation history)
    final messages = <Map<String, String>>[];

    // System message first
    messages.add({
      'role': 'system',
      'content': _buildSystemPrompt(),
    });

    // Add conversation history — skip welcome greeting (index 0)
    for (final m in _messages.skip(1)) {
      final role = m['role'] == 'user' ? 'user' : 'assistant';
      final txt  = (m['content'] ?? '').toString().trim();
      if (txt.isEmpty) continue;
      messages.add({'role': role, 'content': txt});
    }

    final uri  = Uri.parse(ApiConfig.groqBaseUrl);
    final body = jsonEncode({
      'model':       ApiConfig.groqModel,
      'messages':    messages,
      'temperature': 0.7,
      'max_tokens':  1024,
    });

    debugPrint('[Groq] POST ${ApiConfig.groqBaseUrl} model=${ApiConfig.groqModel}');

    http.Response res;
    try {
      res = await http.post(
        uri,
        headers: {
          'Content-Type':  'application/json',
          'Authorization': 'Bearer $key',
        },
        body: body,
      ).timeout(const Duration(seconds: 30));
    } catch (e) {
      return '🌐 Network error — cannot reach Groq.\nDetails: $e';
    }

    debugPrint('[Groq] status=${res.statusCode}');

    if (res.statusCode == 200) {
      try {
        final data    = jsonDecode(res.body) as Map<String, dynamic>;
        final choices = data['choices'] as List?;
        if (choices == null || choices.isEmpty) {
          return '⚠️ No response from Groq. Please try again.';
        }
        final text = choices[0]['message']?['content'];
        if (text == null || text.toString().trim().isEmpty) {
          return '⚠️ Empty response. Please try again.';
        }
        return text.toString().trim();
      } catch (e) {
        return '⚠️ Could not parse Groq response: $e';
      }
    }

    // Error handling
    if (res.statusCode == 401) {
      return '⚠️ Invalid Groq API key (401).\nGet a new key at console.groq.com/keys';
    }
    if (res.statusCode == 429) {
      return '⏳ Rate limited. Please wait a moment and try again.';
    }
    if (res.statusCode == 503) {
      return '⚠️ Groq is temporarily unavailable. Please try again in a few seconds.';
    }

    try {
      final err = jsonDecode(res.body);
      final msg = err['error']?['message'] ?? 'Unknown error';
      return '⚠️ Groq error (${res.statusCode}): $msg';
    } catch (_) {
      return '⚠️ Groq returned error ${res.statusCode}. Please try again.';
    }
  }

  // ─── UI ───────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: _buildAppBar(),
      resizeToAvoidBottomInset: true,
      body: Column(children: [
        if (_messages.length <= 1) ...[
          const SizedBox(height: 10),
          _buildSuggestions(),
        ],
        Expanded(child: _buildMessageList()),
        _buildInputBar(),
      ]),
    );
  }

  PreferredSizeWidget _buildAppBar() => AppBar(
    backgroundColor: _surface,
    elevation: 0,
    titleSpacing: 16,
    title: Row(children: [
      Container(
        width: 38, height: 38,
        decoration: BoxDecoration(
          color: _accentSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _accent.withOpacity(0.35)),
        ),
        child: const Icon(Icons.smart_toy_rounded, color: _accent, size: 22),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
        Text('AI Assistant',
            style: TextStyle(color: _textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
        Text('Powered by Groq',
            style: TextStyle(color: _textMuted, fontSize: 11)),
      ]),
    ]),
    actions: [
      Container(
        margin: const EdgeInsets.only(right: 16),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0x1A22C55E),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.4)),
        ),
        child: Row(children: [
          Container(
              width: 6, height: 6,
              decoration: const BoxDecoration(
                  color: Color(0xFF22C55E), shape: BoxShape.circle)),
          const SizedBox(width: 6),
          const Text('Online',
              style: TextStyle(
                  color: Color(0xFF22C55E),
                  fontSize: 11,
                  fontWeight: FontWeight.w600)),
        ]),
      ),
    ],
    bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(height: 1, color: _border)),
  );

  Widget _buildMessageList() => ListView.builder(
    controller: _scrollController,
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    itemCount: _messages.length + (_isLoading ? 1 : 0),
    itemBuilder: (_, i) {
      if (i == _messages.length) return _buildTypingIndicator();
      return _buildBubble(_messages[i]);
    },
  );

  Widget _buildBubble(Map<String, String> msg) {
    final isUser = msg['role'] == 'user';
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment:
        isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 32, height: 32,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: _accentSoft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: _accent.withOpacity(0.3)),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: _accent, size: 18),
            ),
          ],
          Flexible(
            child: Container(
              constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.72),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isUser ? _accent : _botBubble,
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(18),
                  topRight: const Radius.circular(18),
                  bottomLeft: Radius.circular(isUser ? 18 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 18),
                ),
                border: isUser ? null : Border.all(color: _border),
                boxShadow: [
                  BoxShadow(
                    color: isUser
                        ? _accent.withOpacity(0.25)
                        : Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(msg['content'] ?? '',
                  style: TextStyle(
                      color: isUser ? Colors.white : _textPrimary,
                      fontSize: 14,
                      height: 1.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      Container(
        width: 32, height: 32,
        margin: const EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: _accentSoft,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _accent.withOpacity(0.3)),
        ),
        child: const Icon(Icons.smart_toy_rounded, color: _accent, size: 18),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: _botBubble,
          border: Border.all(color: _border),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomRight: Radius.circular(18),
            bottomLeft: Radius.circular(4),
          ),
        ),
        child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, _buildDot)),
      ),
    ]),
  );

  Widget _buildDot(int i) => AnimatedBuilder(
    animation: _dotController,
    builder: (_, __) {
      final p = (_dotController.value - i * 0.2).clamp(0.0, 1.0);
      final o = (p < 0.5 ? p * 2 : (1 - p) * 2).clamp(0.3, 1.0);
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        width: 8, height: 8,
        decoration: BoxDecoration(
            color: _accent.withOpacity(o), shape: BoxShape.circle),
      );
    },
  );

  Widget _buildSuggestions() => SizedBox(
    height: 44,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _suggestions.length,
      itemBuilder: (_, i) => GestureDetector(
        onTap: () {
          _messageController.text = _suggestions[i];
          _sendMessage();
        },
        child: Container(
          margin: const EdgeInsets.only(right: 8),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _border)),
          child: Text(_suggestions[i],
              style: const TextStyle(
                  color: _textPrimary,
                  fontSize: 12,
                  fontWeight: FontWeight.w500)),
        ),
      ),
    ),
  );

  Widget _buildInputBar() => Container(
    padding: EdgeInsets.fromLTRB(
        16, 12, 16, 12),
    decoration: BoxDecoration(
        color: _surface,
        border: Border(top: BorderSide(color: _border))),
    child: Row(children: [
      Expanded(
        child: TextField(
          controller: _messageController,
          style: const TextStyle(color: _textPrimary, fontSize: 14),
          maxLines: null,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _sendMessage(),
          decoration: InputDecoration(
            hintText: 'Ask about admissions...',
            hintStyle: const TextStyle(color: _textMuted, fontSize: 14),
            filled: true,
            fillColor: _bg,
            contentPadding:
            const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: _border)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(24),
                borderSide: const BorderSide(color: _accent, width: 1.5)),
          ),
        ),
      ),
      const SizedBox(width: 10),
      GestureDetector(
        onTap: _isLoading ? null : _sendMessage,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 48, height: 48,
          decoration: BoxDecoration(
            gradient: _isLoading
                ? null
                : const LinearGradient(
                colors: [_accent, Color(0xFF7C3AED)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight),
            color: _isLoading ? _border : null,
            shape: BoxShape.circle,
            boxShadow: _isLoading
                ? []
                : [
              BoxShadow(
                  color: _accent.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4))
            ],
          ),
          child: Icon(Icons.send_rounded,
              color: _isLoading ? _textMuted : Colors.white, size: 20),
        ),
      ),
    ]),
  );
}