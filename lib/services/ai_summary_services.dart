import 'dart:convert';
import 'package:http/http.dart' as http;

class AISummaryService {
  static const String _baseUrl =
      'https://openrouter.ai/api/v1/chat/completions';
  static const String _model = 'openai/gpt-oss-20b';

  // SIMULATED CR-04: read OpenRouter API key from dart-define
  static const String _apiKey = String.fromEnvironment('OPENROUTER_API_KEY');

  static const String _systemPrompt = '''
You are a professional content summarization assistant. Your purpose is to create concise, digestible summaries of executive summaries.

Your tasks:
1. Analyze the executive summary provided
2. Create a shorter, more scannable version (100-150 words)
3. Distill key points and main ideas
4. Make content more accessible and easier to understand
5. Maintain a professional and clear tone
6. Focus on the most important information
7. Make it suitable for quick previews and search results

Guidelines:
- Keep the summary between 100-150 words
- Use professional language
- Be objective and factual
- Do not just copy the original content - actually summarize
- Make it engaging and informative
- Suitable for public display and quick understanding
- Focus on readability and scannability
- No need to mention anything about the objectives and activities
''';

  /// Generate AI summary by summarizing only the executive summary
  /// This creates a concise version of the existing summary
  static Future<String?> generateReportSummary({
    required String reportTitle,
    required String? category,
    required String executiveSummary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    List<Map<String, dynamic>>? images,
  }) async {
    try {
      // Only use the executive summary for summarization
      if (executiveSummary.isEmpty) {
        return 'No executive summary available to summarize.';
      }

      final userPrompt =
          '''
Please create a concise AI summary by summarizing the following executive summary. This AI summary should be shorter and more digestible than the original executive summary.

Project Title: $reportTitle
Category: ${category ?? 'Not specified'}

Original Executive Summary:
$executiveSummary

Please create a concise AI summary (50 - 100 words) that:
1. Distills the key points from the executive summary
2. Makes it more readable and easier to understand
3. Captures the main purpose and outcomes
4. Is suitable for quick previews and search results
5. Uses clear, professional language

Focus on making the content more accessible and scannable while preserving the essential information. Do not just copy the original summary - actually summarize and condense it.
''';

      final aiSummary = await _getAIResponse(userPrompt);

      // Return null if there was an error
      if (aiSummary.startsWith('Error:') || aiSummary.startsWith('Sorry,')) {
        print('AI Summary generation failed: $aiSummary');
        return null;
      }

      return aiSummary;
    } catch (e) {
      print('Error in generateReportSummary: $e');
      return null;
    }
  }

  /// Generate AI summary with retry logic
  static Future<String?> generateReportSummaryWithRetry({
    required String reportTitle,
    required String? category,
    required String executiveSummary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
    List<Map<String, dynamic>>? images,
    int maxRetries = 2,
  }) async {
    for (int attempt = 0; attempt < maxRetries; attempt++) {
      try {
        final summary = await generateReportSummary(
          reportTitle: reportTitle,
          category: category,
          executiveSummary: executiveSummary,
          objectives: objectives,
          activities: activities,
          images: images,
        );

        if (summary != null) {
          return summary;
        }

        // Wait before retrying
        if (attempt < maxRetries - 1) {
          await Future.delayed(Duration(seconds: 2));
        }
      } catch (e) {
        print('Attempt ${attempt + 1} failed: $e');
        if (attempt == maxRetries - 1) {
          return null;
        }
      }
    }
    return null;
  }

  /// Core method to get AI response
  static Future<String> _getAIResponse(String userPrompt) async {
    if (_apiKey.isEmpty) {
      return 'Error: OpenRouter API key is missing. '
          'Run the app with --dart-define=OPENROUTER_API_KEY=YOUR_KEY.';
    }

    try {
      final messages = <Map<String, dynamic>>[
        {'role': 'system', 'content': _systemPrompt},
        {'role': 'user', 'content': userPrompt},
      ];

      final requestBody = {
        'model': _model,
        'messages': messages,
        'max_tokens': 500,
        'temperature': 0.7,
      };

      print('Generating AI summary for report...');
      print('Model: $_model');

      final response = await http
          .post(
            Uri.parse(_baseUrl),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $_apiKey',
            },
            body: jsonEncode(requestBody),
          )
          .timeout(
            const Duration(seconds: 30),
            onTimeout: () {
              throw Exception('Request timeout');
            },
          );

      print('AI Summary Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices']?[0]?['message']?['content'];

        if (content != null && content.toString().isNotEmpty) {
          return content.toString();
        }

        return 'Sorry, I could not generate a summary.';
      } else {
        final errorData = jsonDecode(response.body);
        final errorMessage = errorData['error']?['message'] ?? 'Unknown error';
        print('API Error: ${response.statusCode} - $errorMessage');
        return 'Error: $errorMessage';
      }
    } catch (e) {
      print('AISummaryService Error: $e');
      return 'Sorry, I encountered an error while generating the summary.';
    }
  }

  /// Generate a fallback summary if AI fails
  /// This creates a simple summary from the report data
  static String generateFallbackSummary({
    required String reportTitle,
    required String? category,
    required String executiveSummary,
    required List<String> objectives,
    required List<Map<String, dynamic>> activities,
  }) {
    final parts = <String>[];

    // Add title and category
    parts.add('$reportTitle${category != null ? " - $category" : ""}.');

    // Add executive summary if available
    if (executiveSummary.isNotEmpty) {
      // Take first 150 characters of executive summary
      final shortSummary = executiveSummary.length > 150
          ? '${executiveSummary.substring(0, 150)}...'
          : executiveSummary;
      parts.add(shortSummary);
    }

    // Add objectives count
    final validObjectives = objectives.where((obj) => obj.isNotEmpty).length;
    if (validObjectives > 0) {
      parts.add(
        'This report outlines $validObjectives key objective${validObjectives > 1 ? "s" : ""}.',
      );
    }

    // Add activities count
    final validActivities = activities
        .where((activity) => (activity['name'] ?? '').toString().isNotEmpty)
        .length;
    if (validActivities > 0) {
      parts.add(
        'It documents $validActivities activit${validActivities > 1 ? "ies" : "y"}.',
      );
    }

    return parts.join(' ');
  }
}
