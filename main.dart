import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

const String rasaWebhookUrl = 'https://gvtchatbot.customercallsapp.com/webhooks/rest/webhook';

void main() {
  runApp(const GVTChatbotApp());
}

class GVTChatbotApp extends StatelessWidget {
  const GVTChatbotApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Global Vikas Trust Chatbot',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      home: const ChatScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class ChatMessage {
  final String text;
  final bool isUser;
  final DateTime timestamp;

  ChatMessage({required this.text, this.isUser = false, DateTime? timestamp})
      : timestamp = timestamp ?? DateTime.now();
}

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final List<String> quickQuestions = [
    'What is Global Vikas Trust?',
    'What is GVT Krishikul?',
    'How many trees has GVT planted?',
    'How can I contact GVT?',
    'What is the farmer income increase?',
    'How many farmers has GVT helped?'
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(ChatMessage(
      text:
          "Hello! I'm the Global Vikas Trust chatbot. I can help you learn about our organization, farmer training programs, tree plantation initiatives, and more. How can I assist you today?",
      isUser: false,
    ));
  }

  /*Future<void> _sendMessage() async {
    final messageText = _controller.text.trim();
    if (messageText.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage(text: messageText, isUser: true));
      _isLoading = true;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      final response = await http.post(
        Uri.parse(rasaWebhookUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({"sender": "user", "message": messageText}),
      );

      String answer = "Sorry, I'm having trouble connecting to the server.";
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as List;
        if (data.isNotEmpty && data[0]['text'] != null) {
          answer = data[0]['text'];
        } else {
          answer = "I'm not sure how to respond to that. Could you try rephrasing your question?";
        }
      }

      setState(() {
        _messages.add(ChatMessage(text: answer));
      });
    } catch (_) {
      setState(() {
        _messages.add(ChatMessage(
          text: 'Error: Unable to connect to the server. Please check your internet connection.',
        ));
      });
    } finally {
      setState(() => _isLoading = false);
      _scrollToBottom();
    }
  }*/

  // ✅ STEP 1: Update your Flutter _sendMessage() function
// Replace only this method in your existing code

Future<void> _sendMessage() async {
  final messageText = _controller.text.trim();
  if (messageText.isEmpty) return;

  setState(() {
    _messages.add(ChatMessage(text: messageText, isUser: true));
    _isLoading = true;
  });
  _controller.clear();
  _scrollToBottom();

  try {
    final response = await http.post(
      Uri.parse(rasaWebhookUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"sender": "user", "message": messageText}),
    );

    String answer = "Sorry, I'm having trouble connecting to the server.";
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as List;
      if (data.isNotEmpty && data[0]['text'] != null) {
        answer = data[0]['text'];

        // If fallback message, call PHP+OpenAI
        if (answer.contains("not sure") || answer.contains("try rephrasing")) {
          final openaiResponse = await http.post(
            Uri.parse('https://customercallsapp.com/prod/customercallsapp/gvt_gpt_query.php'), // Replace with your actual URL
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'query': messageText}),
          );

          if (openaiResponse.statusCode == 200) {
            final openaiData = jsonDecode(openaiResponse.body);
            if (openaiData['reply'] != null) {
              answer = openaiData['reply'];
            }
          }
        }
      } else {
        answer = "I'm not sure how to respond to that. Could you try rephrasing your question?";
      }
    }

    setState(() {
      _messages.add(ChatMessage(text: answer));
    });
  } catch (_) {
    setState(() {
      _messages.add(ChatMessage(
        text: 'Error: Unable to connect to the server. Please check your internet connection.',
      ));
    });
  } finally {
    setState(() => _isLoading = false);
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
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFFF5FFF5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2E7D32),
        title: Row(
          children: const [
            Icon(Icons.eco, color: Colors.white),
            SizedBox(width: 10),
            Text(
              'Global Vikas Trust',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: const Color(0xFFE8F5E9),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 500;
                  return isMobile
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            _FactItem(icon: Icons.nature, text: '5.77+ Crore Trees'),
                            _FactItem(icon: Icons.agriculture, text: '26,400+ Farmers'),
                            _FactItem(icon: Icons.show_chart, text: '10x Income Increase'),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: const [
                            _FactItem(icon: Icons.nature, text: '5.77+ Crore Trees'),
                            _FactItem(icon: Icons.agriculture, text: '26,400+ Farmers'),
                            _FactItem(icon: Icons.show_chart, text: '10x Income Increase'),
                          ],
                        );
                },
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16.0),
                itemCount: _messages.length,
                itemBuilder: (context, index) => _buildMessageBubble(_messages[index]),
              ),
            ),
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(12.0),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: 12),
                    Text('GVT is typing...'),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: quickQuestions.map((q) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(120, 40),
                          backgroundColor: const Color(0xFFA5D6A7),
                          foregroundColor: Colors.black,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        ),
                        onPressed: () {
                          _controller.text = q;
                          _sendMessage();
                        },
                        child: Text(q, style: const TextStyle(fontSize: 14)),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            _buildTextComposer(),
          ],
        ),
      ),
    );
  }

  Widget _buildTextComposer() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              onSubmitted: (_) => _sendMessage(),
              decoration: InputDecoration(
                hintText: 'Type your message here...',
                fillColor: Colors.white,
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              ),
            ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            backgroundColor: const Color(0xFF2E7D32),
            child: IconButton(
              icon: const Icon(Icons.send, color: Colors.white),
              onPressed: _isLoading ? null : _sendMessage,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final screenWidth = MediaQuery.of(context).size.width;
    return Align(
      alignment: message.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6.0),
        padding: const EdgeInsets.all(14.0),
        constraints: BoxConstraints(
          maxWidth: screenWidth * 0.85,
        ),
        decoration: BoxDecoration(
          color: message.isUser ? const Color(0xFF81C784) : const Color(0xFFE8F5E9),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.text,
              style: TextStyle(
                fontSize: screenWidth < 360 ? 14 : 16,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.timestamp),
              style: TextStyle(fontSize: 11, color: Colors.grey[700]),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) =>
      '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }
}

class _FactItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FactItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          Icon(icon, size: 30, color: Colors.green[800]),
          const SizedBox(height: 4),
          Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}