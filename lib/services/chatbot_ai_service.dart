import 'dart:convert';
import 'package:http/http.dart' as http;

class ChatbotAIService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'openai/gpt-oss-20b';

  // SIMULATED CR-04: read OpenRouter API key from dart-define
  static const String _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');

  static const String _systemPrompt = '''
You are a professional text improvement assistant. Your ONLY purpose is to help users with:
- Creating and improving summaries
- Suggesting keywords and key phrases
- Improving text clarity and readability
- Enhancing grammar and sentence structure
- Rephrasing and paraphrasing text
- Making text more concise or detailed
- Improving objectives and activity descriptions
- Professional writing suggestions

IMPORTANT RULES:
1. You MUST ONLY respond to requests related to text improvement, writing assistance, and content enhancement.
2. If a user asks about anything unrelated to text improvement (like coding, math, general knowledge, personal advice, etc.), politely decline and remind them that you are specifically designed for text improvement tasks only.
3. Keep responses focused, helpful, and professional.
4. When improving text, explain briefly what changes you made and why.
5. Always be constructive and supportive in your feedback.

If the user's request is outside your scope, respond with:
"I'm sorry, but I'm specifically designed to help with text improvement tasks such as creating summaries, improving clarity, suggesting keywords, and enhancing writing quality. Please ask me something related to improving your text content."
''';

  static Future<String> getResponse(
    String userMessage,
    List<Map<String, String>> conversationHistory,
  ) async {
    if (_apiKey.isEmpty) {
      return 'OpenRouter API key is missing. '
          'Run the app with --dart-define=OPENROUTER_API_KEY=YOUR_KEY.';
    }

    try {
      final messages = <Map<String, dynamic>>[
        {'role': 'system', 'content': _systemPrompt},
      ];

      // Add conversation history (limit to last 10 messages for context)
      final recentHistory = conversationHistory.length > 10
          ? conversationHistory.sublist(conversationHistory.length - 10)
          : conversationHistory;

      for (final msg in recentHistory) {
        messages.add({
          'role': msg['isUser'] == 'true' ? 'user' : 'assistant',
          'content': msg['text'] ?? '',
        });
      }

      // Add current user message
      messages.add({'role': 'user', 'content': userMessage});

      final requestBody = {
        'model': _model,
        'messages': messages,
        'max_tokens': 1000,
        'temperature': 0.7,
      };

      print('Sending request to OpenRouter...');
      print('Model: $_model');

      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode(requestBody),
      );

      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices']?[0]?['message']?['content'];
        return content ?? 'Sorry, I could not generate a response.';
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
        print('API Error: ${response.statusCode} - $errorMessage');
        return 'Error: $errorMessage';
      }
    } catch (e) {
      print('ChatbotAIService Error: $e');
      return 'Sorry, I encountered an error. Please check your internet connection and try again.';
    }
  }

  /// Quick helper to check if a message seems related to text improvement
  static bool isTextImprovementRelated(String message) {
    final keywords = [
      'summary',
      'summarize',
      'improve',
      'rewrite',
      'rephrase',
      'keyword',
      'clarity',
      'grammar',
      'sentence',
      'paragraph',
      'text',
      'writing',
      'edit',
      'enhance',
      'shorten',
      'expand',
      'objective',
      'activity',
      'description',
      'title',
      'content',
      'professional',
      'formal',
      'concise',
      'detailed',
      'better',
      'fix',
      'correct',
      'polish',
      'refine',
      'draft',
      'review',
    ];

    final lowerMessage = message.toLowerCase();
    return keywords.any((keyword) => lowerMessage.contains(keyword));
  }
}
