import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../chat/presentation/chat_page.dart';
import '../../shared/domain/app_state.dart';

class DriverPage extends StatefulWidget {
  const DriverPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  final MapController _mapController = MapController();
  StreamSubscription<UserAccelerometerEvent>? _sensorSubscription;
  Timer? _positionTimer;
  double acceleration = 0;
  bool isSimulated = false;
  bool locationDenied = false;
  LatLng position = const LatLng(-0.2105, -78.4910);
  DateTime? lastBrakingAt;

  static const destination = LatLng(-0.2105, -78.4910);

  @override
  void initState() {
    super.initState();
    _startSensor();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestLocation());
  }

  void _startSensor() {
    _sensorSubscription?.cancel();
    if (isSimulated) return;
    _sensorSubscription =
        userAccelerometerEventStream().listen((event) {
      final value = event.x.abs() + event.y.abs() + event.z.abs();
      if (!mounted) return;
      setState(() => acceleration = value);
      if (value >= 7.8) {
        _detectBraking();
      }
    });
  }

  Future<void> _detectBraking() async {
    final now = DateTime.now();
    if (lastBrakingAt != null &&
        now.difference(lastBrakingAt!) < const Duration(milliseconds: 900)) {
      return;
    }
    lastBrakingAt = now;
    await widget.appState.recordBraking(position: position);
  }

  Future<void> _requestLocation() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      if (!mounted) return;
      setState(() => locationDenied = true);
      return;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      if (!mounted) return;
      setState(() => locationDenied = true);
      return;
    }

    if (!mounted) return;
    setState(() => locationDenied = false);
    await _sendCurrentPosition();
    _positionTimer?.cancel();
    _positionTimer =
        Timer.periodic(const Duration(seconds: 15), (_) => _sendCurrentPosition());
  }

  Future<void> _sendCurrentPosition() async {
    try {
      final result = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      final current = LatLng(result.latitude, result.longitude);
      if (!mounted) return;
      setState(() => position = current);
      _mapController.move(current, _mapController.camera.zoom);
      await widget.appState.sendPosition(current);
    } catch (_) {
      if (!mounted) return;
      setState(() => locationDenied = true);
    }
  }

  void _simulateBraking() {
    setState(() => acceleration = 7.8);
    _detectBraking();
  }

  void _toggleSimulated(bool value) {
    setState(() {
      isSimulated = value;
      acceleration = 0;
    });
    _startSensor();
  }

  void _exit() {
    _positionTimer?.cancel();
    _sensorSubscription?.cancel();
    widget.appState.exitRole();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    _sensorSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = widget.appState.lastBrakingAt;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text('RutaSegura',
            style: TextStyle(
                color: AppColors.ink, fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton.icon(
              onPressed: _exit,
              icon: const Icon(Icons.logout, size: 18),
              label: const Text('Salir'),
              style: TextButton.styleFrom(
                backgroundColor: AppColors.danger,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: Text('Conductor: Ruta #04',
                  style:
                      TextStyle(fontSize: 13, color: AppColors.textSecondary)),
            ),
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          children: [
            if (locationDenied)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.alertBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.alertBorder),
                ),
                child: const Text(
                  'Se necesita tu ubicación para compartir la posición del vehículo y mostrarla al supervisor.',
                  style: TextStyle(color: AppColors.alertText),
                ),
              ),
            _buildAccelerometerCard(),
            const SizedBox(height: 12),
            _buildLastBrakingCard(last),
            const SizedBox(height: 12),
            _buildMapCard(),
            const SizedBox(height: 12),
            _buildTelemetryCard(),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        height: 72,
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x18000000),
              blurRadius: 12,
              offset: Offset(0, -2),
            )
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                        appState: widget.appState, currentRole: 'Conductor'),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble_outline, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Chat',
                        style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 48,
              child: VerticalDivider(color: AppColors.border),
            ),
            Expanded(
              child: TextButton(
                onPressed: _requestLocation,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_on_outlined, color: AppColors.primary),
                    Text('Punto de Entrega',
                        style: TextStyle(
                            color: AppColors.ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccelerometerCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
              color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.speed_outlined, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Acelerómetro & Conducción',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 96,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F9FB),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.speed,
                      size: 72,
                      color: acceleration >= 7.8
                          ? AppColors.danger
                          : AppColors.success),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Desaceleración',
                        style: TextStyle(
                            fontSize: 15, color: AppColors.textSecondary)),
                    const SizedBox(height: 4),
                    Text('${acceleration.toStringAsFixed(1)} m/s²',
                        style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.successSoft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                              isSimulated
                                  ? Icons.science_outlined
                                  : Icons.check_circle_outline,
                              size: 18,
                              color: AppColors.success),
                          const SizedBox(width: 4),
                          Text(isSimulated ? 'Sensor Simulado' : 'Sensor Real',
                              style: const TextStyle(
                                  color: AppColors.success,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text('Modo simulado',
                  style: TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              const Spacer(),
              Switch(
                value: isSimulated,
                onChanged: _toggleSimulated,
                activeThumbColor: AppColors.primary,
              ),
            ],
          ),
          SizedBox(
            height: 48,
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: isSimulated ? _simulateBraking : null,
              icon: const Icon(Icons.show_chart),
              label: const Text('Simular Frenazo (+7.8 m/s²)'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLastBrakingCard(DateTime? last) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.danger),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Último Frenazo',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ),
          Text(last == null ? 'Sin detectar' : 'Registrado',
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.danger)),
        ],
      ),
    );
  }

  Widget _buildMapCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 280,
        child: Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: MapOptions(initialCenter: position, initialZoom: 13),
              children: [
                TileLayer(
                  urlTemplate:
                      'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                  userAgentPackageName: 'com.example.prueba2',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: position,
                      width: 48,
                      height: 48,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                        child:
                            const Icon(Icons.directions_car, color: Colors.white),
                      ),
                    ),
                    Marker(
                      point: destination,
                      width: 44,
                      height: 44,
                      child: const Icon(Icons.location_on,
                          color: AppColors.navy, size: 44),
                    ),
                  ],
                ),
              ],
            ),
            Positioned(
              top: 12,
              left: 12,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.successSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(locationDenied ? Icons.location_off : Icons.gps_fixed,
                        size: 18, color: AppColors.success),
                    const SizedBox(width: 6),
                    Text(locationDenied ? 'GPS denegado' : 'GPS activo',
                        style: const TextStyle(
                            color: AppColors.success,
                            fontSize: 13,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTelemetryCard() {
    final last = widget.appState.lastPositionSentAt;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.timer_outlined, color: AppColors.success),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Telemetría en tiempo real',
                style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink)),
          ),
          Text(last == null ? 'Sin enviar' : 'Enviada',
              style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
