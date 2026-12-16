import 'package:flutter_test/flutter_test.dart';
import 'package:prueba2/features/shared/domain/app_state.dart';

void main() {
  test('ignores a realtime echo with the same database id', () {
    final messages = <ChatMessage>[];
    final createdAt = DateTime.utc(2026, 12, 16, 21);
    final sent = ChatMessage(
      id: '42',
      sender: 'Conductor',
      text: 'Voy en ruta',
      createdAt: createdAt,
      isSystem: false,
    );
    final realtimeEcho = ChatMessage(
      id: '42',
      sender: 'Conductor',
      text: 'Voy en ruta',
      createdAt: createdAt,
      isSystem: false,
    );

    expect(appendUniqueChatMessage(messages, sent), isTrue);
    expect(appendUniqueChatMessage(messages, realtimeEcho), isFalse);
    expect(messages, hasLength(1));
  });

  test('keeps separate messages even when their text is identical', () {
    final messages = <ChatMessage>[];
    final createdAt = DateTime.utc(2026, 12, 16, 21);

    for (final id in ['42', '43']) {
      expect(
        appendUniqueChatMessage(
          messages,
          ChatMessage(
            id: id,
            sender: 'Conductor',
            text: 'Voy en ruta',
            createdAt: createdAt,
            isSystem: false,
          ),
        ),
        isTrue,
      );
    }

    expect(messages, hasLength(2));
  });

  test('sorts messages chronologically when realtime arrives out of order', () {
    final messages = <ChatMessage>[];
    final earlier = DateTime.utc(2026, 12, 16, 21);
    final later = earlier.add(const Duration(seconds: 1));

    appendUniqueChatMessage(
      messages,
      ChatMessage(
        id: '2',
        sender: 'Supervisor',
        text: 'Después',
        createdAt: later,
        isSystem: false,
      ),
    );
    appendUniqueChatMessage(
      messages,
      ChatMessage(
        id: '1',
        sender: 'Conductor',
        text: 'Antes',
        createdAt: earlier,
        isSystem: false,
      ),
    );

    expect(messages.map((message) => message.text), ['Antes', 'Después']);
  });
}
