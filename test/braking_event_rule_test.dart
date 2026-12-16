import 'package:flutter_test/flutter_test.dart';
import 'package:prueba2/features/shared/domain/app_state.dart';

void main() {
  final firstAt = DateTime.utc(2026, 12, 16, 21);

  BrakingEvent event(String id, DateTime createdAt) {
    return BrakingEvent(
      id: id,
      createdAt: createdAt,
      latitude: 0,
      longitude: 0,
    );
  }

  test('two events less than one minute apart trigger an alert', () {
    final events = [
      event('1', firstAt),
      event('2', firstAt.add(const Duration(seconds: 59))),
    ];

    expect(hasRecentBrakingPair(events), isTrue);
    expect(
      activeBrakingAlertAt(
        events,
        now: firstAt.add(const Duration(seconds: 59)),
      ),
      firstAt.add(const Duration(seconds: 59)),
    );
  });

  test('events one minute apart do not trigger an alert', () {
    expect(
      hasRecentBrakingPair([
        event('1', firstAt),
        event('2', firstAt.add(const Duration(minutes: 1))),
      ]),
      isFalse,
    );
  });

  test('an isolated braking event clears the active alert', () {
    expect(
      activeBrakingAlertAt([
        event('1', firstAt),
        event('2', firstAt.add(const Duration(minutes: 2))),
      ], now: firstAt.add(const Duration(minutes: 2))),
      isNull,
    );
  });

  test('a recent pair does not show as an alert after one minute', () {
    expect(
      activeBrakingAlertAt([
        event('1', firstAt),
        event('2', firstAt.add(const Duration(seconds: 30))),
      ], now: firstAt.add(const Duration(minutes: 2))),
      isNull,
    );
  });

  test('a realtime echo does not add the same braking event twice', () {
    final events = <BrakingEvent>[];
    expect(appendUniqueBrakingEvent(events, event('1', firstAt)), isTrue);
    expect(appendUniqueBrakingEvent(events, event('1', firstAt)), isFalse);
    expect(events, hasLength(1));
  });
}
