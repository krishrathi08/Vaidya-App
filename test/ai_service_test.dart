import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:sanjeevika/services/ai_service.dart';

http.Response reply(String text) => http.Response(
      jsonEncode({
        'candidates': [
          {
            'content': {
              'parts': [
                {'text': text}
              ]
            }
          }
        ]
      }),
      200,
    );

void main() {
  setUp(() {
    SanjeevikaAIService.apiKeyOverride = 'test-key';
    SanjeevikaAIService.initializeConversation();
  });

  tearDown(() {
    SanjeevikaAIService.clientOverride = null;
    SanjeevikaAIService.apiKeyOverride = null;
  });

  test('returns the model text and records both turns', () async {
    SanjeevikaAIService.clientOverride =
        MockClient((request) async => reply('Please drink water.'));

    final answer =
        await SanjeevikaAIService.generateResponse('I have a headache');

    expect(answer, 'Please drink water.');
    final history = SanjeevikaAIService.getConversationHistory();
    expect(history.map((m) => m.role), ['user', 'model']);
    expect(history.first.content, 'I have a headache');
  });

  test('sends the system prompt separately and the message only once',
      () async {
    late Map<String, dynamic> body;
    late Uri url;
    SanjeevikaAIService.clientOverride = MockClient((request) async {
      body = jsonDecode(request.body) as Map<String, dynamic>;
      url = request.url;
      return reply('ok');
    });

    await SanjeevikaAIService.generateResponse('hello');

    expect(url.queryParameters['key'], 'test-key');
    expect(body['systemInstruction'], isNotNull);
    final contents = body['contents'] as List;
    expect(contents, hasLength(1));
    expect(contents.first['parts'][0]['text'], 'hello');
  });

  test('returns a friendly message and drops the turn on HTTP errors',
      () async {
    SanjeevikaAIService.clientOverride =
        MockClient((request) async => http.Response('{"error":"nope"}', 500));

    final answer = await SanjeevikaAIService.generateResponse('hello');

    expect(answer, contains('trouble connecting'));
    expect(answer, isNot(contains('nope')));
    expect(SanjeevikaAIService.getConversationHistory(), isEmpty);
  });

  test('handles a reply with no candidates (blocked by safety filters)',
      () async {
    SanjeevikaAIService.clientOverride = MockClient(
        (request) async => http.Response(jsonEncode({'candidates': []}), 200));

    final answer = await SanjeevikaAIService.generateResponse('hello');

    expect(answer, contains('trouble connecting'));
  });

  test('does not call the network when no API key is configured', () async {
    SanjeevikaAIService.apiKeyOverride = '';
    var called = false;
    SanjeevikaAIService.clientOverride = MockClient((request) async {
      called = true;
      return reply('x');
    });

    final answer = await SanjeevikaAIService.generateResponse('hello');

    expect(called, isFalse);
    expect(answer, SanjeevikaAIService.notConfiguredMessage);
    expect(SanjeevikaAIService.isApiKeyConfigured(), isFalse);
  });

  test('trims history to the most recent messages', () {
    SanjeevikaAIService.loadConversationHistoryFromJson([
      for (var i = 0; i < 60; i++)
        AiMessage(
          role: i.isEven ? 'user' : 'model',
          content: 'm$i',
          timestamp: DateTime.utc(2026, 1, 1),
        ).toJson()
    ]);

    SanjeevikaAIService.trimConversationHistory(maxMessages: 10);

    final history = SanjeevikaAIService.getConversationHistory();
    expect(history, hasLength(10));
    expect(history.first.content, 'm50');
    expect(history.last.content, 'm59');
  });

  test('initializeConversation clears the history', () async {
    SanjeevikaAIService.clientOverride =
        MockClient((request) async => reply('ok'));
    await SanjeevikaAIService.generateResponse('hello');
    expect(SanjeevikaAIService.getMessageCount(), 2);

    SanjeevikaAIService.initializeConversation();

    expect(SanjeevikaAIService.isConversationInitialized(), isFalse);
  });
}
