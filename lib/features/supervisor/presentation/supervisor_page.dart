import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../../../core/theme/app_theme.dart';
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
  DateTime? routeUpdatedAt;

  @override
  void initState() {
    super.initState();
    widget.appState.addListener(_onAppStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _calculateRoute());
  }

  void _onAppStateChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    widget.appState.removeListener(_onAppStateChanged);
    super.dispose();
  }

  Future<void> _calculateRoute() async {
    setState(() {
      routeLoading = true;
      routeFailed = false;
    });
    final vehicle = widget.appState.vehiclePosition;
    final uri = Uri.parse(
      'https://router.project-osrm.org/route/v1/driving/'
      '${vehicle.longitude},${vehicle.latitude};'
      '${destination.longitude},${destination.latitude}'
      '?overview=full&geometries=geojson',
    );

    try {
      final response = await http.get(uri);
      if (response.statusCode != 200) throw Exception('route error');
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final route = (data['routes'] as List).first as Map<String, dynamic>;
      final meters = (route['distance'] as num).toDouble();
      final seconds = (route['duration'] as num).toDouble();
      final coordinates =
          ((route['geometry']['coordinates'] as List)).cast<List>();
      final points = coordinates
          .map((point) => LatLng(
                (point[1] as num).toDouble(),
                (point[0] as num).toDouble(),
              ))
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
        routeUpdatedAt = DateTime.now();
        routeLoading = false;
      });
      if (points.isNotEmpty) {
        _mapController.fitCamera(
          CameraFit.coordinates(coordinates: points, padding: const EdgeInsets.all(40)),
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
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.navy,
        foregroundColor: Colors.white,
        surfaceTintColor: AppColors.navy,
        toolbarHeight: 64,
        title: const Text('RutaSegura',
            style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: _exit,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFDCE6EF),
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Salir'),
            ),
          ),
        ],
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 16, bottom: 8),
              child: Text('Panel de Supervisor - Monitoreo En Vivo',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          AnimatedBuilder(
            animation: widget.appState,
            builder: (context, _) {
              final alert = widget.appState.lastAlertAt;
              if (alert == null) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.alertBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.alertBorder, width: 1.5),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        color: AppColors.alertBorder),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('ALERTA: CONDUCCIÓN BRUSCA',
                              style: TextStyle(
                                  color: AppColors.alertText,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700)),
                          SizedBox(height: 4),
                          Text(
                            'Se detectaron dos frenazos antes de que pasara un minuto',
                            style: TextStyle(
                                color: AppColors.alertText, fontSize: 15),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 16,
                    offset: Offset(0, 4))
              ],
            ),
            child: routeFailed
                ? _buildRouteError()
                : _buildEtaContent(),
          ),
          Expanded(
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16)),
                    child: FlutterMap(
                      mapController: _mapController,
                      options:
                          MapOptions(initialCenter: vehicle, initialZoom: 13),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
                          userAgentPackageName: 'com.example.prueba2',
                        ),
                        if (routePoints.isNotEmpty)
                          PolylineLayer(
                            polylines: [
                              Polyline(
                                  points: routePoints,
                                  strokeWidth: 6,
                                  color: const Color(0xFF2F6FE4)),
                            ],
                          ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: vehicle,
                              width: 48,
                              height: 48,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border:
                                      Border.all(color: Colors.white, width: 3),
                                ),
                                child: const Icon(Icons.directions_car,
                                    color: Colors.white),
                              ),
                            ),
                            Marker(
                              point: destination,
                              width: 48,
                              height: 48,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: AppColors.navy,
                                  borderRadius: BorderRadius.circular(24),
                                  border:
                                      Border.all(color: Colors.white, width: 2),
                                ),
                                child: const Icon(Icons.flag,
                                    color: Colors.white),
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
                  right: 28,
                  bottom: 16,
                  child: Material(
                    elevation: 8,
                    borderRadius: BorderRadius.circular(16),
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatPage(
                              appState: widget.appState,
                              currentRole: 'Supervisor'),
                        ),
                      ),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        height: 72,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.chat_bubble_outline,
                                color: AppColors.navy),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Chat con Conductor',
                                      style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.ink)),
                                  Text('Última posición',
                                      style: TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary)),
                                ],
                              ),
                            ),
                            Icon(Icons.chevron_right),
                          ],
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.alt_route, color: AppColors.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tiempo estimado de llegada',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink)),
              const SizedBox(height: 8),
              Text('Distancia: ${distance ?? 'Calculando...'}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
              Text('Tiempo por carretera: ${duration ?? 'Calculando...'}',
                  style: const TextStyle(
                      fontSize: 15, fontWeight: FontWeight.w700)),
            ],
          ),
        ),
        Column(
          children: [
            OutlinedButton.icon(
              onPressed: routeLoading ? null : _calculateRoute,
              icon: const Icon(Icons.refresh, size: 18),
              label: const Text('Actualizar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
            if (routeUpdatedAt != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Actualizado hace ${DateTime.now().difference(routeUpdatedAt!).inSeconds}s',
                  style: const TextStyle(
                      fontSize: 13, color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildRouteError() {
    return Row(
      children: [
        const Expanded(
          child: Text('No se pudo calcular el tiempo de llegada',
              style: TextStyle(
                  color: AppColors.alertText,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
        ),
        OutlinedButton(
          onPressed: _calculateRoute,
          child: const Text('Reintentar'),
        ),
      ],
    );
  }
}
