import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/models/sensor_data.dart';

class AirQualityBadge extends StatelessWidget {
  final double pm25;
  const AirQualityBadge({super.key, required this.pm25});

  @override
  Widget build(BuildContext context) {
    final temp   = SensorData(
      temperature: 0, humidity: 0,
      pressure: 0,   lightLux: 0,
      pm25:     pm25, timestamp: DateTime.now(),
    );
    final color = AppColors.forPm25(pm25);
    final label = temp.airQualityLabel;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color:        color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.air, color: color, size: 14),
          const SizedBox(width: 6),
          Text(
            'Air: $label',
            style: TextStyle(
              color:      color,
              fontSize:   12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}