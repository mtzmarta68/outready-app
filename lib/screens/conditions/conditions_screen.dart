import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/sensor_provider.dart';
import '../../core/models/sensor_data.dart';

class ConditionsScreen extends StatelessWidget {
  const ConditionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sensor = context.watch<SensorProvider>();
    final data   = sensor.latestData;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(AppStrings.navConditions),
        actions: [
          // Connection status pill
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: sensor.isConnected
                  ? AppColors.aqGood.withOpacity(0.15)
                  : AppColors.aqUnhealthy.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: sensor.isConnected
                    ? AppColors.aqGood.withOpacity(0.4)
                    : AppColors.aqUnhealthy.withOpacity(0.4),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width:  7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: sensor.isConnected
                        ? AppColors.aqGood
                        : AppColors.aqUnhealthy,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  sensor.statusLabel,
                  style: TextStyle(
                    color: sensor.isConnected
                        ? AppColors.aqGood
                        : AppColors.aqUnhealthy,
                    fontSize:   12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: data == null
          ? _buildNoData(context, sensor)
          : RefreshIndicator(
              color:     AppColors.primary,
              onRefresh: () async => sensor.reconnect(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Temperature & Humidity
                    _SectionTitle(title: 'Temperature & Humidity'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DetailCard(
                            icon:  Icons.thermostat_outlined,
                            color: _tempColor(data.temperature),
                            label: AppStrings.temperature,
                            value: '${data.temperature.toStringAsFixed(1)}°C',
                            subtitle: _tempLabel(data.temperature),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DetailCard(
                            icon:  Icons.water_drop_outlined,
                            color: _humidityColor(data.humidity),
                            label: AppStrings.humidity,
                            value: '${data.humidity.toStringAsFixed(0)}%',
                            subtitle: _humidityLabel(data.humidity),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Pressure
                    _SectionTitle(title: 'Atmospheric Pressure'),
                    const SizedBox(height: 12),
                    _WideCard(
                      icon:     Icons.compress_outlined,
                      color:    AppColors.textSecondary,
                      label:    AppStrings.pressure,
                      value:    '${data.pressure.toStringAsFixed(1)} hPa',
                      subtitle: _pressureLabel(data.pressure),
                      progress: ((data.pressure - 950) / 100).clamp(0.0, 1.0),
                    ),
                    const SizedBox(height: 24),

                    // Light
                    _SectionTitle(title: 'Ambient Light'),
                    const SizedBox(height: 12),
                    _WideCard(
                      icon:     Icons.light_mode_outlined,
                      color:    const Color(0xFFFFD166),
                      label:    AppStrings.lightLevel,
                      value:    '${data.lightLux.toStringAsFixed(0)} lux',
                      subtitle: _lightLabel(data.lightLux),
                      progress: (data.lightLux / 100000).clamp(0.0, 1.0),
                    ),
                    const SizedBox(height: 24),

                    // Air Quality
                    _SectionTitle(title: 'Air Quality (PM2.5)'),
                    const SizedBox(height: 12),
                    _AirQualityCard(pm25: data.pm25),
                    const SizedBox(height: 24),

                    // Last updated
                    Center(
                      child: Text(
                        'Last updated: ${_formatTime(data.timestamp)}',
                        style: const TextStyle(
                          color:    AppColors.textHint,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildNoData(BuildContext context, SensorProvider sensor) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.sensors_off_outlined,
              color: AppColors.textHint, size: 64),
          const SizedBox(height: 16),
          Text(
            'No sensor data available.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Make sure your OutReady device\nis connected to the same WiFi.',
            style: TextStyle(color: AppColors.textHint, fontSize: 13),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          TextButton.icon(
            onPressed: sensor.reconnect,
            icon:  const Icon(Icons.refresh),
            label: const Text('Retry connection'),
          ),
        ],
      ),
    );
  }

  // Helper: colori si etichete
  Color _tempColor(double t) {
    if (t < 5)  return AppColors.aqUnhealthy;
    if (t < 10) return const Color(0xFF85B7EB);
    if (t < 25) return AppColors.aqGood;
    if (t < 32) return AppColors.aqModerate;
    return AppColors.aqUnhealthy;
  }

  String _tempLabel(double t) {
    if (t < 5)  return 'Very cold';
    if (t < 10) return 'Cold';
    if (t < 20) return 'Ideal for running';
    if (t < 28) return 'Warm';
    return 'Too hot for intense activity';
  }

  Color _humidityColor(double h) {
    if (h < 40) return const Color(0xFF85B7EB);
    if (h < 70) return AppColors.aqGood;
    if (h < 85) return AppColors.aqModerate;
    return AppColors.aqUnhealthy;
  }

  String _humidityLabel(double h) {
    if (h < 40) return 'Dry';
    if (h < 70) return 'Comfortable';
    if (h < 85) return 'Humid';
    return 'Very humid';
  }

  String _pressureLabel(double p) {
    if (p < 1000) return 'Low pressure — possible rain';
    if (p < 1015) return 'Normal pressure';
    return 'High pressure — clear skies';
  }

  String _lightLabel(double lux) {
    if (lux < 100)   return 'Dark / overcast';
    if (lux < 1000)  return 'Cloudy / indoor light';
    if (lux < 10000) return 'Bright outdoors';
    return 'Direct sunlight';
  }

  String _formatTime(DateTime t) {
    return '${t.hour.toString().padLeft(2, '0')}:'
        '${t.minute.toString().padLeft(2, '0')}:'
        '${t.second.toString().padLeft(2, '0')}';
  }
}

// --- Sub-widgets ---

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _DetailCard extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  final String   value;
  final String   subtitle;

  const _DetailCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              color:      AppColors.textPrimary,
              fontSize:   26,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color:        color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              subtitle,
              style: TextStyle(
                color:    color,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WideCard extends StatelessWidget {
  final IconData icon;
  final Color    color;
  final String   label;
  final String   value;
  final String   subtitle;
  final double   progress;

  const _WideCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color:    AppColors.textSecondary,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                subtitle,
                style: TextStyle(
                  color:    color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              color:      AppColors.textPrimary,
              fontSize:   28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value:            progress,
              backgroundColor:  AppColors.border,
              color:            color,
              minHeight:        6,
            ),
          ),
        ],
      ),
    );
  }
}

class _AirQualityCard extends StatelessWidget {
  final double pm25;
  const _AirQualityCard({required this.pm25});

  @override
  Widget build(BuildContext context) {
    final color = AppColors.forPm25(pm25);
    final data  = SensorData(
      temperature: 0, humidity: 0,
      pressure: 0,   lightLux: 0,
      pm25:     pm25, timestamp: DateTime.now(),
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color:        AppColors.backgroundCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.air, color: color, size: 22),
              const SizedBox(width: 10),
              Text(
                data.airQualityLabel,
                style: TextStyle(
                  color:      color,
                  fontSize:   18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                '${pm25.toStringAsFixed(1)}',
                style: TextStyle(
                  color:      color,
                  fontSize:   42,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 8),
              const Text(
                'µg/m³',
                style: TextStyle(
                  color:    AppColors.textSecondary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // PM2.5 scale bar
          _Pm25ScaleBar(pm25: pm25),
          const SizedBox(height: 12),

          // Info text
          Text(
            _pm25Info(pm25),
            style: const TextStyle(
              color:    AppColors.textSecondary,
              fontSize: 13,
              height:   1.5,
            ),
          ),
        ],
      ),
    );
  }

  String _pm25Info(double pm25) {
    if (pm25 <= 12)  return 'Air quality is excellent. Perfect for all outdoor activities.';
    if (pm25 <= 35)  return 'Air quality is acceptable. Sensitive individuals should limit prolonged outdoor activity.';
    if (pm25 <= 55)  return 'Unhealthy for sensitive groups. Consider reducing intense outdoor exercise.';
    if (pm25 <= 150) return 'Unhealthy. Avoid prolonged outdoor activity. Wear a mask if going outside.';
    return 'Hazardous. Stay indoors. Outdoor activity is not recommended.';
  }
}

class _Pm25ScaleBar extends StatelessWidget {
  final double pm25;
  const _Pm25ScaleBar({required this.pm25});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _ScaleSegment(color: AppColors.aqGood,      flex: 2),
            _ScaleSegment(color: AppColors.aqModerate,  flex: 2),
            _ScaleSegment(color: AppColors.aqSensitive, flex: 2),
            _ScaleSegment(color: AppColors.aqUnhealthy, flex: 2),
            _ScaleSegment(color: AppColors.aqHazardous, flex: 2),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text('0',   style: TextStyle(color: AppColors.textHint, fontSize: 10)),
            Text('12',  style: TextStyle(color: AppColors.textHint, fontSize: 10)),
            Text('35',  style: TextStyle(color: AppColors.textHint, fontSize: 10)),
            Text('55',  style: TextStyle(color: AppColors.textHint, fontSize: 10)),
            Text('150+',style: TextStyle(color: AppColors.textHint, fontSize: 10)),
          ],
        ),
      ],
    );
  }
}

class _ScaleSegment extends StatelessWidget {
  final Color color;
  final int   flex;
  const _ScaleSegment({required this.color, required this.flex});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        height: 8,
        color:  color,
      ),
    );
  }
}

