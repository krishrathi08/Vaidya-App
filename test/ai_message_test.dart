import 'package:flutter_test/flutter_test.dart';
import 'package:sanjeevika/services/ai_service.dart';

void main() {
  group('AiMessage', () {
    test('toJson / fromJson round trip', () {
      final original = AiMessage(
        role: 'user',
        content: 'I feel dizzy after my tablet',
        timestamp: DateTime.utc(2026, 6, 1, 9, 30),
      );
      final copy = AiMessage.fromJson(original.toJson());
      expect(copy.role, 'user');
      expect(copy.content, original.content);
      expect(copy.timestamp, original.timestamp);
    });

    test('toJson stores the timestamp as ISO 8601', () {
      final json = AiMessage(
        role: 'model',
        content: 'ok',
        timestamp: DateTime.utc(2026, 1, 2, 3, 4, 5),
      ).toJson();
      expect(json['timestamp'], '2026-01-02T03:04:05.000Z');
    });
  });
}
