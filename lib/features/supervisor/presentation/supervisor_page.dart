import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../core/config/map_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/fade_slide_in.dart';
import '../../../core/widgets/press_scale.dart';
import '../../chat/presentation/chat_page.dart';
import '../../shared/domain/app_state.dart';

class SupervisorPage extends StatefulWidget {
  const SupervisorPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<SupervisorPage> createState() => _SupervisorPageState();
}

class _SupervisorPageState extends State<SupervisorPage> {
  static const destination = LatLng(-0.2105, -78.4910);
  final MapController _mapController = MapController();
  List<LatLng> routePoints = [];
  String? distance;
  String? duration;
  bool routeLoading = false;
  bool routeFailed = false;
  bool _hasVehiclePosition = false;
  bool _mapReady = false;
  DateTime? routeUpdatedAt;
  DateTime? _lastNotifiedAlertAt;

  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onAppStateChanged);
    _hasVehiclePosition = widget.appState.vehiclePosition != null;
    final alert = widget.appState.lastAlertAt;
    if (alert != null) _showAlertNotification(alert);
    if (_hasVehiclePosition) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _calculateRoute());
    }
  }

  void _onAppStateChanged() {
    if (!mounted) return;
    final vehicle = widget.appState.vehiclePosition;
    final alert = widget.appState.lastAlertAt;
    if (alert != null) _showAlertNotification(alert);
    if (vehicle != null && !_hasVehiclePosition) {
      _hasVehiclePosition = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _mapReady) _mapController.move(vehicle, 13);
      });
      _calculateRoute();
    } else if (vehicle == null) {
      _hasVehiclePosition = false;
    }
    setState(() {});
  }

  void _showAlertNotification(DateTime alertAt) {
    if (_lastNotifiedAlertAt == alertAt) return;
    _lastNotifiedAlertAt = alertAt;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.white),
                SizedBox(width: 10),
                Expanded(
                  child: Text('Alerta: dos frenazos en menos de un minuto.'),
                ),
              ],
            ),
          ),
        );
    });
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  Future<void> _calculateRoute() async {
    final vehicle = widget.appState.vehiclePosition;
    if (vehicle == null) return;
    setState(() {
      routeLoading = true;
      routeFailed = false;
      routeUpdatedAt = null;
      distance = null;
      duration = null;
      routePoints = [];
    });
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${vehicle.longitude},${vehicle.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) throw Exception('route error');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final route = (data['routes'] as List).first as Map<String, dynamic>;
      final meters = (route['distance'] as num).toDouble();
      final seconds = (route['duration'] as num).toDouble();
      final coordinates = ((route['geometry']['coordinates'] as List))
          .cast<List>();
      final points = coordinates
          .map(
            (point) => LatLng(
              (point[1] as num).toDouble(),
              (point[0] as num).toDouble(),
            ),
          )
          .toList();
      if (!mounted) return;
      setState(() {
        distance = meters >= 1000
            ? '${(meters / 1000).toStringAsFixed(1)} km'
            : '${meters.round()} m';
        duration = seconds >= 3600
            ? '${(seconds / 3600).toStringAsFixed(1)} h'
            : '${(seconds / 60).ceil()} min';
        routePoints = points;
        routeLoading = false;
        routeUpdatedAt = DateTime.now();
      });
      if (points.isNotEmpty) {
        _mapController.fitCamera(
          CameraFit.coordinates(
            coordinates: points,
            padding: const EdgeInsets.all(40),
          ),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        routeLoading = false;
        routeFailed = true;
        distance = null;
        duration = null;
      });
    }
  }

  void _exit() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final vehicle = widget.appState.vehiclePosition;
    final mapCenter = vehicle ?? destination;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.deep,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.deep,
        title: const Text(
          'Panel supervisor',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: PressScale(
              child: TextButton(
                onPressed: _exit,
                style: TextButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.ink,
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
      body: Column(
        children: [
          if (widget.appState.lastAlertAt case final alert?)
            FadeSlideIn(
              key: ValueKey(alert),
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.alertBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.alertAccent, width: 1.5),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          color: AppColors.alertAccent,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Conducción brusca detectada',
                            style: TextStyle(
                              color: AppColors.alertAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Se registraron dos frenazos en menos de un minuto. Revisa el chat para más información.',
                      style: TextStyle(color: AppColors.ink, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0A141A19),
                  blurRadius: 14,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            child: routeFailed ? _buildRouteError() : _buildEtaContent(),
          ),
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: mapCenter,
                        initialZoom: 13,
                        onMapReady: () {
                          _mapReady = true;
                          final currentPosition =
                              widget.appState.vehiclePosition;
                          if (currentPosition != null && vehicle == null) {
                            _mapController.move(currentPosition, 13);
                          }
                        },
                      ),
                      children: [
                        if (MapConfig.apiKey.isNotEmpty) ...[
                          TileLayer(
                            urlTemplate: MapConfig.tileUrl(),
                            userAgentPackageName: 'com.example.prueba2',
                          ),
                        ] else
                          const ColoredBox(
                            color: Color(0xFFF3F5F8),
                            child: Center(
                              child: Padding(
                                padding: EdgeInsets.all(16),
                                child: Text(
                                  'Configura CARTO_API_KEY para mostrar el mapa.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        MarkerLayer(
                          markers: [
                            if (vehicle != null)
                              Marker(
                                point: vehicle,
                                width: 48,
                                height: 48,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.vehicle,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.directions_car,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            Marker(
                              point: destination,
                              width: 166,
                              height: 82,
                              alignment: Alignment.bottomCenter,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.surface,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Text(
                                      'Punto de Entrega',
                                      style: TextStyle(
                                        color: AppColors.ink,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.location_on,
                                    color: AppColors.vehicle,
                                    size: 38,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  bottom: 96,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 3,
                    ),
                    color: Colors.white.withValues(alpha: 0.85),
                    child: const Text(
                      '© OpenStreetMap · CARTO',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 28,
                  right: 28,
                  bottom: 16,
                  child: PressScale(
                    child: Material(
                      elevation: 8,
                      borderRadius: BorderRadius.circular(14),
                      child: InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChatPage(
                              appState: widget.appState,
                              currentRole: 'Supervisor',
                            ),
                          ),
                        ),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          height: 62,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.chat_bubble_outline,
                                color: AppColors.deep,
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Chat con conductor',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEtaContent() {
    final hasPosition = widget.appState.vehiclePosition != null;
    final routeStatus = !hasPosition
        ? 'Esperando la ubicación del conductor para consultar la ruta.'
        : routeLoading
        ? 'Consultando la ruta por carretera...'
        : routeUpdatedAt == null
        ? 'La consulta se realiza al abrir o al tocar Actualizar.'
        : 'Ruta actualizada a las ${_formatTime(routeUpdatedAt!)}.';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Tiempo estimado de llegada',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          routeStatus,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _EtaValue(
                label: 'Distancia',
                value:
                    distance ??
                    (routeLoading
                        ? 'Calculando'
                        : widget.appState.vehiclePosition == null
                        ? '—'
                        : 'Calculando'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _EtaValue(
                label: 'Por carretera',
                value:
                    duration ??
                    (routeLoading
                        ? 'Calculando'
                        : widget.appState.vehiclePosition == null
                        ? '—'
                        : 'Calculando'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerRight,
          child: PressScale(
            child: OutlinedButton(
              onPressed: routeLoading || widget.appState.vehiclePosition == null
                  ? null
                  : _calculateRoute,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deep,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: routeLoading
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 8),
                        Text('Consultando ruta...'),
                      ],
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.refresh, size: 18),
                        SizedBox(width: 8),
                        Text('Actualizar'),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRouteError() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'No se pudo calcular el tiempo de llegada',
          style: TextStyle(
            color: AppColors.alertAccent,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Comprueba la conexión e inténtalo de nuevo.',
          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: PressScale(
            child: OutlinedButton(
              onPressed: routeLoading ? null : _calculateRoute,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.deep,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text('Reintentar'),
            ),
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:'
        '${time.minute.toString().padLeft(2, '0')}';
  }
}

class _EtaValue extends StatelessWidget {
  const _EtaValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.ink,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    );
  }
}
