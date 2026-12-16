import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/press_scale.dart';
import '../../chat/presentation/chat_page.dart';
import '../../shared/domain/app_state.dart';
import '../domain/acceleration_magnitude.dart';

class DriverPage extends StatefulWidget {
  const DriverPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<DriverPage> createState() => _DriverPageState();
}

class _DriverPageState extends State<DriverPage> {
  final LinearAccelerationFilter _accelerationFilter =
      LinearAccelerationFilter();
  StreamSubscription<AccelerometerEvent>? _sensorSubscription;
  Timer? _positionTimer;
  Timer? _sensorTimeoutTimer;
  double acceleration = 0;
  bool isSimulated = false;
  bool sensorUnavailable = false;
  bool _receivedSensorSample = false;
  bool locationDenied = false;
  LatLng? position;
  DateTime? lastBrakingAt;

  @override
  void initState() {
    super.initState();
    _startSensor();
    WidgetsBinding.instance.addPostFrameCallback((_) => _requestLocation());
  }

  void _startSensor() {
    _sensorSubscription?.cancel();
    _sensorTimeoutTimer?.cancel();
    _accelerationFilter.reset();
    _receivedSensorSample = false;
    sensorUnavailable = false;
    if (isSimulated) return;
    _sensorSubscription =
        accelerometerEventStream(samplingPeriod: SensorInterval.uiInterval)
            .listen(
              (event) {
                final value = _accelerationFilter.addSample(
                  event.x,
                  event.y,
                  event.z,
                );
                if (!mounted) return;
                if (!_receivedSensorSample) {
                  _receivedSensorSample = true;
                  _sensorTimeoutTimer?.cancel();
                }
                setState(() {
                  acceleration = value;
                  sensorUnavailable = false;
                });
                if (value >= 7.8) {
                  _detectBraking();
                }
              },
              onError: (Object _) {
                if (!mounted) return;
                _sensorTimeoutTimer?.cancel();
                setState(() {
                  acceleration = 0;
                  sensorUnavailable = true;
                });
              },
              cancelOnError: true,
            );
    _sensorTimeoutTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted || _receivedSensorSample || isSimulated) return;
      setState(() => sensorUnavailable = true);
    });
  }

  Future<void> _detectBraking() async {
    final now = DateTime.now();
    if (lastBrakingAt != null &&
        now.difference(lastBrakingAt!) < const Duration(milliseconds: 900)) {
      return;
    }
    lastBrakingAt = now;
    final currentPosition = position;
    if (currentPosition == null) {
      if (mounted) setState(() => locationDenied = true);
      return;
    }
    await widget.appState.recordBraking(position: currentPosition);
  }

  Future<void> _requestLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() => locationDenied = true);
        return;
      }

      var permission = await Geolocator.checkPermission();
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
      _positionTimer = Timer.periodic(
        const Duration(seconds: 15),
        (_) => _sendCurrentPosition(),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => locationDenied = true);
    }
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
      setState(() {
        position = current;
        locationDenied = false;
      });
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
    _sensorTimeoutTimer?.cancel();
    widget.appState.exitRole();
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _positionTimer?.cancel();
    _sensorSubscription?.cancel();
    _sensorTimeoutTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Conductor',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: AppColors.ink, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: PressScale(
              child: TextButton(
                onPressed: _exit,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.danger,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text('Salir'),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          children: [
            if (locationDenied)
              Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.systemBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.systemBorder),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: AppColors.alertAccent,
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Necesitamos tu ubicación para mostrar el vehículo al supervisor y calcular la llegada.',
                        style: TextStyle(color: AppColors.ink, fontSize: 15),
                      ),
                    ),
                  ],
                ),
              ),
            _buildAccelerometerCard(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: PressScale(
            child: SizedBox(
              height: 52,
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ChatPage(
                      appState: widget.appState,
                      currentRole: 'Conductor',
                    ),
                  ),
                ),
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Chat'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deep,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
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
            color: Color(0x14000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.speed_outlined, color: AppColors.sage),
              SizedBox(width: 8),
              Text(
                'Acelerómetro',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 132,
                height: 94,
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: acceleration),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 300),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, _) => CustomPaint(
                    painter: _AccelerometerGaugePainter(value: value),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Aceleración del teléfono',
                      style: TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${acceleration.toStringAsFixed(2)} m/s²',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.soft,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isSimulated
                                ? Icons.science_outlined
                                : sensorUnavailable
                                ? Icons.sensors_off_outlined
                                : Icons.sensors,
                            size: 18,
                            color: AppColors.sage,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isSimulated
                                ? 'Lectura simulada'
                                : sensorUnavailable
                                ? 'Sensor real no disponible'
                                : 'Sensor real',
                            style: const TextStyle(
                              color: AppColors.deep,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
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
              const Expanded(
                child: Text(
                  'Modo simulado',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Switch(
                value: isSimulated,
                onChanged: _toggleSimulated,
                activeTrackColor: AppColors.sage,
              ),
            ],
          ),
          if (isSimulated) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Lectura simulada',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Slider(
              value: acceleration.clamp(0, 15).toDouble(),
              min: 0,
              max: 15,
              onChanged: (value) => setState(() => acceleration = value),
            ),
          ],
          PressScale(
            child: SizedBox(
              height: 48,
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _simulateBraking,
                icon: const Icon(Icons.bolt_outlined),
                label: const Text('Simular frenazo'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deep,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccelerometerGaugePainter extends CustomPainter {
  const _AccelerometerGaugePainter({required this.value});

  final double value;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 8);
    final radius = size.width * 0.42;
    final arcRect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = math.pi;
    final trackPaint = Paint()
      ..color = AppColors.soft
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, startAngle, math.pi, false, trackPaint);

    final progress = (value / 15).clamp(0.0, 1.0);
    final valuePaint = Paint()
      ..color = value >= 7.8 ? AppColors.danger : AppColors.sage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, startAngle, math.pi * progress, false, valuePaint);

    final angle = startAngle + math.pi * progress;
    final needleEnd = Offset(
      center.dx + math.cos(angle) * (radius - 10),
      center.dy + math.sin(angle) * (radius - 10),
    );
    canvas.drawLine(
      center,
      needleEnd,
      Paint()
        ..color = AppColors.deep
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(center, 5, Paint()..color = AppColors.deep);
  }

  @override
  bool shouldRepaint(covariant _AccelerometerGaugePainter oldDelegate) =>
      oldDelegate.value != value;
}
