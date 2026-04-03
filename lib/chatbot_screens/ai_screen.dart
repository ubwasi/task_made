import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'ai_data/ai_header.dart';
import 'ai_data/ai_input.dart';
import 'ai_data/chat.dart';
import 'ai_data/chat_message.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  List<ChatMessage> messages = [];
  bool _isTyping = false;
  static const _apiKey = 'AIzaSyDLPPyG89BC4_FJ6p4V0UMz9DRVED3QdQ4';
  final _model = GenerativeModel(
    model: 'gemini-2.5-flash',
    apiKey: _apiKey,
  );

  Future<void> _handleSend() async {
    final String userPrompt = _textController.text.trim();
    if (userPrompt.isEmpty) return;

    setState(() {
      messages.add(ChatMessage(text: userPrompt, isUser: true));
      _isTyping = true;
    });

    _textController.clear();
    _scrollToBottom();

    try {
      final content = [Content.text(userPrompt)];
      final response = await _model.generateContent(content);

      if (response.text != null) {
        setState(() {
          messages.add(ChatMessage(text: response.text!, isUser: false));
          _isTyping = false;
        });
        _scrollToBottom();
      }
    } catch (e) {

      setState(() {
        messages.add(ChatMessage(
            text: "try again",
            isUser: false
        ));
        _isTyping = false;
      });
      _scrollToBottom();
    }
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

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F12),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'AI Assistant',
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                messages.clear();
              });
            },
            child: const Text('Clear', style: TextStyle(color: Color(0xFF7B78FF))),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? SingleChildScrollView(
              child: Column(
                children: const [
                  SizedBox(height: 60),
                  AiHeader(),
                  SizedBox(height: 32),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return ChatBubble(message: messages[index]);
              },
            ),
          ),

          if (_isTyping)
            const Padding(
              padding: EdgeInsets.only(bottom: 10),
              child: SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Color(0xFF7B78FF),
                ),
              ),
            ),

          AiInputField(
            controller: _textController,
            onSend: _handleSend,
          ),
        ],
      ),
    );
  }
}