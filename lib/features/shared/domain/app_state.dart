import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ChatMessage {
  const ChatMessage({
    required this.sender,
    required this.text,
    required this.createdAt,
    required this.isSystem,
  });

  final String sender;
  final String text;
  final DateTime createdAt;
  final bool isSystem;
}

class BrakingEvent {
  const BrakingEvent({
    required this.createdAt,
    required this.latitude,
    required this.longitude,
  });

  final DateTime createdAt;
  final double latitude;
  final double longitude;
}

class AppState extends ChangeNotifier {
  AppState(this._client) {
    _subscribe();
  }

  final SupabaseClient _client;
  final List<ChatMessage> messages = [];
  final List<BrakingEvent> brakingEvents = [];
  LatLng vehiclePosition = const LatLng(-0.2105, -78.4910);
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
            final row = payload.newRecord;
            messages.add(
              ChatMessage(
                sender: row['sender']?.toString() ?? '',
                text: row['text']?.toString() ?? '',
                createdAt: DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                    DateTime.now(),
                isSystem: row['is_system'] == true,
              ),
            );
            messages.sort((a, b) => a.createdAt.compareTo(b.createdAt));
            notifyListeners();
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
              vehiclePosition = LatLng(latitude, longitude);
              lastPositionSentAt =
                  DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                      DateTime.now();
              notifyListeners();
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
            final row = payload.newRecord;
            final latitude = (row['latitude'] as num?)?.toDouble();
            final longitude = (row['longitude'] as num?)?.toDouble();
            if (latitude != null && longitude != null) {
              brakingEvents.add(
                BrakingEvent(
                  createdAt: DateTime.tryParse(
                        row['created_at']?.toString() ?? '',
                      ) ??
                      DateTime.now(),
                  latitude: latitude,
                  longitude: longitude,
                ),
              );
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
      messages
        ..clear()
        ..addAll(
          messageRows.map(
            (row) => ChatMessage(
              sender: row['sender']?.toString() ?? '',
              text: row['text']?.toString() ?? '',
              createdAt:
                  DateTime.tryParse(row['created_at']?.toString() ?? '') ??
                      DateTime.now(),
              isSystem: row['is_system'] == true,
            ),
          ),
        );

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
          vehiclePosition = LatLng(latitude, longitude);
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
        'created_at': now.toIso8601String(),
      });
    } catch (_) {
      dataError = 'No se pudo guardar la posición.';
      notifyListeners();
    }
  }

  Future<void> recordBraking({required LatLng position}) async {
    final now = DateTime.now();
    brakingEvents.add(
      BrakingEvent(
        createdAt: now,
        latitude: position.latitude,
        longitude: position.longitude,
      ),
    );

    final repeated =
        lastBrakingAt != null && now.difference(lastBrakingAt!) < const Duration(minutes: 1);
    lastBrakingAt = now;

    try {
      await _client.from('braking_events').insert({
        'latitude': position.latitude,
        'longitude': position.longitude,
        'created_at': now.toIso8601String(),
      });
    } catch (_) {
      dataError = 'No se pudo guardar el frenazo.';
    }

    if (repeated) {
      lastAlertAt = now;
      await sendSystemMessage(
        'Alerta: conducción brusca detectada.',
      );
    }
    notifyListeners();
  }

  Future<void> sendMessage({
    required String sender,
    required String text,
  }) async {
    final now = DateTime.now();
    final localMessage = ChatMessage(
      sender: sender,
      text: text,
      createdAt: now,
      isSystem: false,
    );
    messages.add(localMessage);
    notifyListeners();

    try {
      await _client.from('messages').insert({
        'sender': sender,
        'text': text,
        'is_system': false,
        'created_at': now.toIso8601String(),
      });
    } catch (_) {
      dataError = 'No se pudo enviar el mensaje.';
      notifyListeners();
    }
  }

  Future<void> sendSystemMessage(String text) async {
    final now = DateTime.now();
    messages.add(
      ChatMessage(
        sender: 'Sistema',
        text: text,
        createdAt: now,
        isSystem: true,
      ),
    );
    notifyListeners();
    try {
      await _client.from('messages').insert({
        'sender': 'Sistema',
        'text': text,
        'is_system': true,
        'created_at': now.toIso8601String(),
      });
    } catch (_) {
      dataError = 'No se pudo guardar el mensaje del sistema.';
      notifyListeners();
    }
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
