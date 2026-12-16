import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatMessage {
  const ChatMessage({
    this.id,
    required this.sender,
    required this.text,
    required this.createdAt,
    required this.isSystem,
  });

  final String? id;
  final String sender;
  final String text;
  final DateTime createdAt;
  final bool isSystem;
}

bool appendUniqueChatMessage(List<ChatMessage> messages, ChatMessage message) {
  if (message.id != null && messages.any((item) => item.id == message.id)) {
    return false;
  }
  messages.add(message);
  messages.sort((a, b) {
    final byTime = a.createdAt.compareTo(b.createdAt);
    if (byTime != 0) return byTime;
    final leftId = int.tryParse(a.id ?? '');
    final rightId = int.tryParse(b.id ?? '');
    if (leftId != null && rightId != null) return leftId.compareTo(rightId);
    return (a.id ?? '').compareTo(b.id ?? '');
  });
  return true;
}

class BrakingEvent {
  const BrakingEvent({
    this.id,
    required this.createdAt,
    required this.latitude,
    required this.longitude,
  });

  final String? id;
  final DateTime createdAt;
  final double latitude;
  final double longitude;
}

bool appendUniqueBrakingEvent(List<BrakingEvent> events, BrakingEvent event) {
  if (event.id != null && events.any((item) => item.id == event.id)) {
    return false;
  }
  events.add(event);
  events.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return true;
}

bool hasRecentBrakingPair(
  List<BrakingEvent> events, {
  Duration window = const Duration(minutes: 1),
}) {
  if (events.length < 2) return false;
  final sorted = [...events]
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final interval = sorted.last.createdAt.difference(
    sorted[sorted.length - 2].createdAt,
  );
  return interval >= Duration.zero && interval < window;
}

DateTime? activeBrakingAlertAt(
  List<BrakingEvent> events, {
  DateTime? now,
  Duration window = const Duration(minutes: 1),
}) {
  if (!hasRecentBrakingPair(events, window: window)) return null;
  final occurredAt = events
      .reduce(
        (latest, event) =>
            event.createdAt.isAfter(latest.createdAt) ? event : latest,
      )
      .createdAt;
  final age = (now ?? DateTime.now()).difference(occurredAt);
  return age >= Duration.zero && age < window ? occurredAt : null;
}

class AppState extends ChangeNotifier {
  AppState(this._client) {
    _subscribe();
  }

  final SupabaseClient _client;
  final List<ChatMessage> messages = [];
  final List<BrakingEvent> brakingEvents = [];
  LatLng? vehiclePosition;
  DateTime? lastBrakingAt;
  DateTime? lastPositionSentAt;
  DateTime? lastAlertAt;
  bool isConnected = false;
  String? dataError;

  RealtimeChannel? _messagesChannel;
  RealtimeChannel? _positionsChannel;
  RealtimeChannel? _eventsChannel;

  void _subscribe() {
    _messagesChannel = _client.channel('public:messages');
    _messagesChannel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'messages',
          callback: (payload) {
            if (_appendMessage(_messageFromRow(payload.newRecord))) {
              notifyListeners();
            }
          },
        )
        .subscribe();

    _positionsChannel = _client.channel('public:positions');
    _positionsChannel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'positions',
          callback: (payload) {
            final row = payload.newRecord;
            final latitude = (row['latitude'] as num?)?.toDouble();
            final longitude = (row['longitude'] as num?)?.toDouble();
            if (latitude != null && longitude != null) {
              final createdAt =
                  DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                  DateTime.now();
              if (lastPositionSentAt == null ||
                  !createdAt.isBefore(lastPositionSentAt!)) {
                vehiclePosition = LatLng(latitude, longitude);
                lastPositionSentAt = createdAt;
                notifyListeners();
              }
            }
          },
        )
        .subscribe();

    _eventsChannel = _client.channel('public:braking_events');
    _eventsChannel!
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'braking_events',
          callback: (payload) {
            final event = _brakingEventFromRow(payload.newRecord);
            if (event != null && _appendBrakingEvent(event)) {
              if (lastBrakingAt == null ||
                  event.createdAt.isAfter(lastBrakingAt!)) {
                lastBrakingAt = event.createdAt;
              }
              _updateDrivingAlert();
              notifyListeners();
            }
          },
        )
        .subscribe();

    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      final messageRows = await _client
          .from('messages')
          .select()
          .order('created_at', ascending: true);
      for (final row in messageRows) {
        _appendMessage(_messageFromRow(row));
      }

      final brakingRows = await _client
          .from('braking_events')
          .select()
          .order('created_at', ascending: false)
          .limit(2);
      for (final row in brakingRows) {
        final event = _brakingEventFromRow(row);
        if (event != null) _appendBrakingEvent(event);
      }
      if (brakingEvents.isNotEmpty) {
        if (lastBrakingAt == null ||
            brakingEvents.last.createdAt.isAfter(lastBrakingAt!)) {
          lastBrakingAt = brakingEvents.last.createdAt;
        }
        _updateDrivingAlert();
      }

      final positionRows = await _client
          .from('positions')
          .select()
          .order('created_at', ascending: false)
          .limit(1);
      if (positionRows.isNotEmpty) {
        final row = positionRows.first;
        final latitude = (row['latitude'] as num?)?.toDouble();
        final longitude = (row['longitude'] as num?)?.toDouble();
        if (latitude != null && longitude != null) {
          final createdAt =
              DateTime.tryParse(row['created_at']?.toString() ?? '') ??
              DateTime.now();
          if (lastPositionSentAt == null ||
              !createdAt.isBefore(lastPositionSentAt!)) {
            vehiclePosition = LatLng(latitude, longitude);
            lastPositionSentAt = createdAt;
          }
        }
      }

      isConnected = true;
      dataError = null;
    } catch (_) {
      isConnected = false;
      dataError =
          'No se pudo conectar con Supabase. Comprueba las tablas y permisos.';
    }
    notifyListeners();
  }

  Future<void> sendPosition(LatLng position) async {
    final now = DateTime.now();
    vehiclePosition = position;
    lastPositionSentAt = now;
    notifyListeners();
    try {
      await _client.from('positions').insert({
        'latitude': position.latitude,
        'longitude': position.longitude,
      });
    } catch (_) {
      dataError = 'No se pudo guardar la posición.';
      notifyListeners();
    }
  }

  Future<void> recordBraking({required LatLng position}) async {
    final now = DateTime.now();
    final previousBrakingAt = lastBrakingAt;
    final sincePrevious = previousBrakingAt == null
        ? null
        : now.difference(previousBrakingAt);
    final repeated =
        sincePrevious != null &&
        sincePrevious >= Duration.zero &&
        sincePrevious < const Duration(minutes: 1);

    try {
      final inserted = await _client
          .from('braking_events')
          .insert({
            'latitude': position.latitude,
            'longitude': position.longitude,
          })
          .select()
          .single();
      final event = _brakingEventFromRow(inserted);
      if (event == null) {
        throw const FormatException('Invalid braking event response');
      }
      _appendBrakingEvent(event);
      if (lastBrakingAt == null || event.createdAt.isAfter(lastBrakingAt!)) {
        lastBrakingAt = event.createdAt;
      }
      if (repeated) {
        lastAlertAt = event.createdAt;
        await sendSystemMessage(
          'Alerta: se registraron dos frenazos en menos de un minuto.',
        );
      }
      _updateDrivingAlert();
    } catch (_) {
      dataError = 'No se pudo guardar el frenazo.';
    }

    notifyListeners();
  }

  Future<void> sendMessage({
    required String sender,
    required String text,
  }) async {
    try {
      final inserted = await _client
          .from('messages')
          .insert({'sender': sender, 'text': text, 'is_system': false})
          .select()
          .single();
      if (_appendMessage(_messageFromRow(inserted))) notifyListeners();
    } catch (_) {
      dataError = 'No se pudo enviar el mensaje.';
      notifyListeners();
    }
  }

  Future<void> sendSystemMessage(String text) async {
    try {
      final inserted = await _client
          .from('messages')
          .insert({'sender': 'Sistema', 'text': text, 'is_system': true})
          .select()
          .single();
      if (_appendMessage(_messageFromRow(inserted))) notifyListeners();
    } catch (_) {
      dataError = 'No se pudo guardar el mensaje del sistema.';
      notifyListeners();
    }
  }

  bool _appendMessage(ChatMessage message) {
    return appendUniqueChatMessage(messages, message);
  }

  bool _appendBrakingEvent(BrakingEvent event) {
    return appendUniqueBrakingEvent(brakingEvents, event);
  }

  void _updateDrivingAlert() {
    lastAlertAt = activeBrakingAlertAt(brakingEvents);
  }

  BrakingEvent? _brakingEventFromRow(Map<String, dynamic> row) {
    final latitude = (row['latitude'] as num?)?.toDouble();
    final longitude = (row['longitude'] as num?)?.toDouble();
    if (latitude == null || longitude == null) return null;
    return BrakingEvent(
      id: row['id']?.toString(),
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
      latitude: latitude,
      longitude: longitude,
    );
  }

  ChatMessage _messageFromRow(Map<String, dynamic> row) {
    return ChatMessage(
      id: row['id']?.toString(),
      sender: row['sender']?.toString() ?? '',
      text: row['text']?.toString() ?? '',
      createdAt:
          DateTime.tryParse(row['created_at']?.toString() ?? '') ??
          DateTime.now(),
      isSystem: row['is_system'] == true,
    );
  }

  void exitRole() {
    lastPositionSentAt = null;
  }

  @override
  void dispose() {
    if (_messagesChannel != null) _client.removeChannel(_messagesChannel!);
    if (_positionsChannel != null) _client.removeChannel(_positionsChannel!);
    if (_eventsChannel != null) _client.removeChannel(_eventsChannel!);
    super.dispose();
  }
}
