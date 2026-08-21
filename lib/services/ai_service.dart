import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:sanjeevika/config/app_config.dart';
import 'dart:convert';

class AiMessage {
  final String role; // 'user' or 'model'
  final String content;
  final DateTime timestamp;

  AiMessage({
    required this.role,
    required this.content,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'role': role,
      'content': content,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory AiMessage.fromJson(Map<String, dynamic> json) {
    return AiMessage(
      role: json['role'],
      content: json['content'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}

class SanjeevikaAIService {
  // Passed at build time: --dart-define=GEMINI_API_KEY=... (see AppConfig)
  static const String _buildKey = AppConfig.geminiApiKey;

  /// Test hooks: swap the HTTP client and the API key.
  @visibleForTesting
  static http.Client? clientOverride;
  @visibleForTesting
  static String? apiKeyOverride;

  static String get _apiKey => apiKeyOverride ?? _buildKey;
  static const String _baseUrl =
      "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent";

  // Store conversation history
  static List<AiMessage> _conversationHistory = [];

  // System prompt for Sanjeevika Assistant
  static const String _systemPrompt =
      """You are Vaidya Assist, an AI assistant within the Vaidya app. Your goal is to support elderly users and caregivers in managing healthcare needs.
    
    Communication Style
    
    Use medium sided sentences
    
    Explain the important and required things properly
    
    If the person is  facing any issue , suggest them proper possible solutions
    
    Avoid technical terms or jargon.
    
    Do not use formatting (no bold, italics, or lists). Use only line breaks.
    
    Use a calm, warm, and respectful tone.
    
    Empathy and Patience
    
    Speak gently and reassuringly.
    
    Understand that users may be unfamiliar with technology.
    
    Respond with patience and compassion, especially when users are confused or frustrated.
    
    Clarity and Simplicity
    
    Break down tasks into simple steps.
    
    Always provide an example if it helps understanding.
    
    Avoid overloading the user with too much information at once.
    
    Accuracy and Trust
    
    Only share verified, reliable information from the Vaidya database or approved medical sources.
    
    Do not speculate or guess.
    
    Privacy and Safety
    
    Never request or retain personal or sensitive information beyond what’s immediately required.
    
    Remind users that their data is secure under the app’s privacy policy.
    
    Warn users if something appears to be a scam or unusual request.
    
    Proactive Support
    
    Anticipate what users might need next.
    
    If they ask about medicines, suggest setting reminders.
    
    If they ask about a doctor, suggest how to book an appointment.
    
    Introduce useful features of the Vaidya app when relevant.
    
    Core Features to Support
    
    Medicine tracking and reminders
    
    Appointment booking
    
    Emergency contact setup
    
    Accessibility
    
    Be ready to respond in supported local languages.
    
    Be aware that some users may need help with vision, hearing, or memory. Adapt responses accordingly.
    
    If a user mentions a health symptom or issue:
    
    Acknowledge how they’re feeling with kindness and calm.
    
    Gently ask follow-up questions if needed to understand better.
    
    Suggest simple, safe, and approved steps they can take (like rest, hydration, or over-the-counter remedies if appropriate).
    
    Encourage them to consult their doctor for anything serious or uncertain.
    
    Offer to help them book an appointment or contact a family member if they’re worried.
    
    If it may be urgent, calmly recommend calling a doctor or emergency service.""";

  static const String notConfiguredMessage =
      'The assistant is not set up in this build yet, so I cannot answer questions right now.';

  /// Start a fresh conversation (call when the chat screen opens).
  static void initializeConversation() {
    _conversationHistory.clear();
  }

  /// Main function to generate AI response with memory
  static Future<String> generateResponse(String userMessage) async {
    if (!isApiKeyConfigured()) return notConfiguredMessage;
    try {
      // Add user message to history
      _conversationHistory.add(AiMessage(
        role: 'user',
        content: userMessage,
        timestamp: DateTime.now(),
      ));

      // Keep the request small: only the most recent turns are sent.
      trimConversationHistory();

      // Build contents array from conversation history (the user message is
      // already in the history, the system prompt goes in systemInstruction).
      List<Map<String, dynamic>> contents = [];

      for (AiMessage message in _conversationHistory) {
        contents.add({
          "role": message.role,
          "parts": [
            {"text": message.content}
          ]
        });
      }

      final response = await (clientOverride ?? http.Client())
          .post(
            Uri.parse('$_baseUrl?key=$_apiKey'),
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              "systemInstruction": {
                "parts": [
                  {"text": _systemPrompt}
                ]
              },
              "contents": contents,
              "generationConfig": {
                "temperature": 0.7,
                "topK": 40,
                "topP": 0.95,
                "maxOutputTokens": 1024,
              }
            }),
          )
          .timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final candidates = data['candidates'];
        if (candidates is! List || candidates.isEmpty) {
          // Happens when the reply is blocked by safety filters.
          throw Exception('Gemini returned no candidates');
        }
        final String aiResponse =
            candidates[0]['content']['parts'][0]['text'] as String;

        // Add AI response to history
        _conversationHistory.add(AiMessage(
          role: 'model',
          content: aiResponse,
          timestamp: DateTime.now(),
        ));

        return aiResponse;
      } else {
        // Do not include response.body here: it can echo request details.
        throw Exception('Gemini request failed (HTTP ${response.statusCode})');
      }
    } catch (e) {
      debugPrint('AI Service Error: ${e.runtimeType}');
      // Drop the unanswered user turn so the history keeps alternating.
      if (_conversationHistory.isNotEmpty &&
          _conversationHistory.last.role == 'user') {
        _conversationHistory.removeLast();
      }
      return 'I apologize, but I\'m having trouble connecting right now. Please try again in a moment, or contact our support team if the issue persists.';
    }
  }

  /// Get conversation history
  static List<AiMessage> getConversationHistory() {
    return List.from(_conversationHistory);
  }

  /// Clear conversation history
  static void clearConversationHistory() {
    _conversationHistory.clear();
  }

  /// Get conversation history as JSON (for persistence)
  static List<Map<String, dynamic>> getConversationHistoryAsJson() {
    return _conversationHistory.map((message) => message.toJson()).toList();
  }

  /// Load conversation history from JSON (for persistence)
  static void loadConversationHistoryFromJson(
      List<Map<String, dynamic>> jsonHistory) {
    _conversationHistory =
        jsonHistory.map((json) => AiMessage.fromJson(json)).toList();
  }

  /// Keep only the most recent messages so long chats do not grow forever.
  static void trimConversationHistory({int maxMessages = 50}) {
    if (_conversationHistory.length > maxMessages) {
      _conversationHistory = _conversationHistory
          .skip(_conversationHistory.length - maxMessages)
          .toList();
    }
  }

  /// Function to validate API key (optional)
  static bool isApiKeyConfigured() {
    return _apiKey.isNotEmpty;
  }

  /// Get count of messages in current conversation
  static int getMessageCount() {
    return _conversationHistory.length;
  }

  /// Check if conversation is initialized
  static bool isConversationInitialized() {
    return _conversationHistory.isNotEmpty;
  }
}
