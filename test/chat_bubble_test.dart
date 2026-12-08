import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeevika/models/chat_message.dart';
import 'package:sanjeevika/view/widgets/chat/chat_bubble.dart';

Widget host(ChatMessage message) => MaterialApp(
      home: Scaffold(body: ChatBubble(message: message)),
    );

void main() {
  testWidgets('bot message shows the AI Assistant label, text and time',
      (tester) async {
    await tester.pumpWidget(host(
        ChatMessage(text: 'Drink some water', isBot: true, time: '10:30')));

    expect(find.text('AI Assistant'), findsOneWidget);
    expect(find.text('Drink some water'), findsOneWidget);
    expect(find.text('10:30'), findsOneWidget);
  });

  testWidgets('user message has no AI Assistant label', (tester) async {
    await tester.pumpWidget(
        host(ChatMessage(text: 'I feel dizzy', isBot: false, time: '10:31')));

    expect(find.text('AI Assistant'), findsNothing);
    expect(find.text('I feel dizzy'), findsOneWidget);
  });

  testWidgets('bot bubbles are left aligned and user bubbles right aligned',
      (tester) async {
    Future<CrossAxisAlignment> alignmentFor(bool isBot) async {
      await tester
          .pumpWidget(host(ChatMessage(text: 'x', isBot: isBot, time: '1:00')));
      final column = tester.widget<Column>(find
          .descendant(
              of: find.byType(ChatBubble), matching: find.byType(Column))
          .first);
      return column.crossAxisAlignment;
    }

    expect(await alignmentFor(true), CrossAxisAlignment.start);
    expect(await alignmentFor(false), CrossAxisAlignment.end);
  });
}
