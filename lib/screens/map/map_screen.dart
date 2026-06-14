import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/sensor_provider.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final Completer<GoogleMapController> _controller = Completer();

  static const LatLng _craiovaCenter = LatLng(44.3302, 23.7949);

  LatLng? _currentPosition;
  Set<Marker>   _markers   = {};
  Set<Polyline> _polylines = {};
  bool          _loadingLocation = true;
  bool          _showRoutes = true;

  final List<_RunningRoute> _routes = [
    _RunningRoute(
      id:    'parc_romanescu',
      name:  'Parc Nicolae Romanescu',
      color: Colors.green,
      points: const [
        LatLng(44.30191543568854, 23.799156329117373),
        LatLng(44.302670474424936, 23.805697975074064),
        LatLng(44.30166604376582, 23.81017643443381),
        LatLng(44.29975410792875, 23.81438213814909),
        LatLng(44.29753548539719, 23.817514326726375),
        LatLng(44.2932240797583, 23.812780393222436),
        LatLng(44.2938322569088, 23.809897549101446),
        LatLng(44.296025986438096, 23.807045050708044),
        LatLng(44.29572191000966, 23.803540119171476),
        LatLng(44.29801330431997, 23.8023262900679),
        LatLng(44.298360806607924, 23.79897308646986),
        LatLng(44.30180856885227, 23.79903377792504),
        LatLng(44.30191543568854, 23.799156329117373),
      ],
      distanceKm: 5.8,
    ),
    _RunningRoute(
      id:    'parc_tineretului',
      name:  'Parc Tineretului',
      color: Colors.blue,
      points: const [
        LatLng(44.30934013148131, 23.7652521667004),
        LatLng(44.30636511471046, 23.761686521196072),
        LatLng(44.30721203264746, 23.759622998691437),
        LatLng(44.30646283663453, 23.754130387318813),
        LatLng(44.30824352397853, 23.752218673474616),
        LatLng(44.310425857908534, 23.754282182950693),
        LatLng(44.312108696820125, 23.756224309516412),
        LatLng(44.31238011793205, 23.76091272442897),
        LatLng(44.31208698307695, 23.76526733633804),
        LatLng(44.3108601435374, 23.767027388538228),
        LatLng(44.309557277010434, 23.765494929294967),
        LatLng(44.30934013148131, 23.7652521667004),
      ],
      distanceKm: 4.2,
    ),
    _RunningRoute(
      id:    'parc_pedagogic',
      name:  'Parc Pedagogic',
      color: Colors.orange,
      points: const [
        LatLng(44.33426056503922, 23.794552658757226),
        LatLng(44.33362170503965, 23.794715051855437),
        LatLng(44.33351200110722, 23.79592397825327),
        LatLng(44.33336357781318, 23.797304319588115),
        LatLng(44.33363622466234, 23.797532121017557),
        LatLng(44.33401050702993, 23.796920891439548),
        LatLng(44.334336388877965, 23.795441309789943),
        LatLng(44.33430089688422, 23.794545892290056),
        LatLng(44.33361525188071, 23.794699263549482),
        LatLng(44.33426056503922, 23.794552658757226),
      ],
      distanceKm: 1.2,
    ),
    _RunningRoute(
      id:    'gradina_botanica',
      name:  'Grădina Botanică',
      color: Colors.purple,
      points: const [
        LatLng(44.32391671480753, 23.790567306872784),
        LatLng(44.3229611095425, 23.78984846927565),
        LatLng(44.32278841142879, 23.788990165188558),
        LatLng(44.32339477824354, 23.787187720928845),
        LatLng(44.32353293689428, 23.78344335755599),
        LatLng(44.32358128981115, 23.78284513179889),
        LatLng(44.325347557126655, 23.78244458541699),
        LatLng(44.325817300119674, 23.783173448505362),
        LatLng(44.32587366902605, 23.785497930787212),
        LatLng(44.32394770070047, 23.790481778391516),
        LatLng(44.32391671480753, 23.790567306872784),
      ],
      distanceKm: 2.3,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initLocation();
    _buildPolylines();
  }

  Future<void> _initLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() => _loadingLocation = false);
        return;
      }
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _loadingLocation = false;
      });
      _buildMarkers();
      _moveCameraToLocation();
    } catch (e) {
      setState(() => _loadingLocation = false);
    }
  }

  void _buildMarkers() {
    final sensor = context.read<SensorProvider>();
    final score  = sensor.latestData?.activityScore ?? 0;
    final hue    = score >= 80
        ? BitmapDescriptor.hueGreen
        : score >= 60
            ? BitmapDescriptor.hueYellow
            : BitmapDescriptor.hueRed;

    final markers = <Marker>{};

    if (_currentPosition != null) {
      markers.add(Marker(
        markerId:    const MarkerId('my_location'),
        position:    _currentPosition!,
        icon:        BitmapDescriptor.defaultMarkerWithHue(hue),
        infoWindow:  InfoWindow(
          title:   'You are here',
          snippet: 'Activity Score: $score/100',
        ),
      ));
    }

    for (final route in _routes) {
      double routeHue;
      if (route.color == Colors.green)  routeHue = BitmapDescriptor.hueGreen;
      else if (route.color == Colors.blue) routeHue = BitmapDescriptor.hueCyan;
      else if (route.color == Colors.orange) routeHue = BitmapDescriptor.hueOrange;
      else routeHue = BitmapDescriptor.hueViolet;

      markers.add(Marker(
        markerId:   MarkerId(route.id),
        position:   route.points.first,
        icon:       BitmapDescriptor.defaultMarkerWithHue(routeHue),
        infoWindow: InfoWindow(
          title:   route.name,
          snippet: '${route.distanceKm} km',
        ),
      ));
    }

    setState(() => _markers = markers);
  }

  void _buildPolylines() {
    final polylines = <Polyline>{};
    for (final route in _routes) {
      polylines.add(Polyline(
        polylineId: PolylineId(route.id),
        points:     route.points,
        color:      route.color,
        width:      4,
        patterns:   [PatternItem.dash(20), PatternItem.gap(10)],
      ));
    }
    setState(() => _polylines = polylines);
  }

  Future<void> _moveCameraToLocation() async {
    if (_currentPosition == null) return;
    final controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(_currentPosition!, 14),
    );
  }

  Future<void> _moveCameraToRoute(_RunningRoute route) async {
    final controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newLatLngZoom(route.points.first, 15),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sensor = context.watch<SensorProvider>();
    final score  = sensor.latestData?.activityScore ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Running Map'),
        actions: [
          IconButton(
            icon: Icon(
              _showRoutes ? Icons.layers : Icons.layers_clear,
              color: AppColors.primary,
            ),
            onPressed: () => setState(() => _showRoutes = !_showRoutes),
            tooltip: 'Toggle routes',
          ),
          IconButton(
            icon: const Icon(Icons.my_location, color: AppColors.primary),
            onPressed: _moveCameraToLocation,
            tooltip: 'My location',
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _currentPosition ?? _craiovaCenter,
              zoom:   13,
            ),
            onMapCreated: (controller) {
              _controller.complete(controller);
              _buildMarkers();
            },
            markers:                 _markers,
            polylines:               _showRoutes ? _polylines : {},
            myLocationEnabled:       true,
            myLocationButtonEnabled: false,
            mapType:                 MapType.normal,
            zoomControlsEnabled:     false,
          ),

          if (_loadingLocation)
            const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),

          Positioned(
            top:   16,
            left:  16,
            right: 16,
            child: _ActivityScoreOverlay(score: score, sensor: sensor),
          ),

          Positioned(
            bottom: 16,
            left:   16,
            right:  16,
            child: _RoutesList(
              routes: _routes,
              onTap:  _moveCameraToRoute,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityScoreOverlay extends StatelessWidget {
  final int            score;
  final SensorProvider sensor;

  const _ActivityScoreOverlay({
    required this.score,
    required this.sensor,
  });

  Color get _scoreColor {
    if (score >= 80) return AppColors.aqGood;
    if (score >= 60) return Colors.orange;
    return AppColors.aqUnhealthy;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        children: [
          Container(
            width:  48,
            height: 48,
            decoration: BoxDecoration(
              color:  _scoreColor.withOpacity(0.15),
              shape:  BoxShape.circle,
              border: Border.all(color: _scoreColor, width: 2),
            ),
            child: Center(
              child: Text(
                '$score',
                style: TextStyle(
                  color:      _scoreColor,
                  fontSize:   16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sensor.latestData?.activityRecommendation ??
                      'Connect device for live data',
                  style: const TextStyle(
                    color:      AppColors.textPrimary,
                    fontSize:   13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (sensor.latestData != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${sensor.latestData!.temperature.toStringAsFixed(1)}°C  '
                    '${sensor.latestData!.humidity.toStringAsFixed(0)}%  '
                    'PM2.5: ${sensor.latestData!.pm25.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color:    AppColors.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            width:  8,
            height: 8,
            decoration: BoxDecoration(
              color: sensor.isConnected
                  ? AppColors.aqGood
                  : AppColors.aqUnhealthy,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoutesList extends StatelessWidget {
  final List<_RunningRoute>          routes;
  final void Function(_RunningRoute) onTap;

  const _RoutesList({required this.routes, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        border:       Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Running Routes — Craiova',
            style: TextStyle(
              color:      AppColors.textPrimary,
              fontSize:   13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing:    8,
            runSpacing: 8,
            children: routes.map((route) => GestureDetector(
              onTap: () => onTap(route),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color:        route.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                      color: route.color.withOpacity(0.5), width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width:  8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: route.color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${route.name}  ${route.distanceKm}km',
                      style: TextStyle(
                        color:      route.color,
                        fontSize:   11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }
}

class _RunningRoute {
  final String       id;
  final String       name;
  final Color        color;
  final List<LatLng> points;
  final double       distanceKm;

  const _RunningRoute({
    required this.id,
    required this.name,
    required this.color,
    required this.points,
    required this.distanceKm,
  });
}