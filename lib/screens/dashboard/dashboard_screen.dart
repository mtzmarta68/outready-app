import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/auth_provider.dart';
import '../../providers/sensor_provider.dart';
import '../widgets/activity_score_ring.dart';
import '../widgets/sensor_card.dart';
import '../widgets/air_quality_badge.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth   = context.watch<AuthProvider>();
    final sensor = context.watch<SensorProvider>();
    final data   = sensor.latestData;
    final name   = auth.profile?.name.split(' ').first ?? 'there';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color:     AppColors.primary,
          onRefresh: () async => sensor.reconnect(),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, $name',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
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
                            const SizedBox(width: 6),
                            Text(
                              sensor.statusLabel,
                              style: TextStyle(
                                color:    sensor.isConnected
                                    ? AppColors.aqGood
                                    : AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () {},
                      icon: const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                // --------------------------------------------------------
                // BANNER DEMO MODE — apare doar cand demo e activ
                // --------------------------------------------------------
                if (sensor.isDemoMode) ...[
                  const SizedBox(height: 12),
                  Container(
                    width:   double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color:        AppColors.aqModerate.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: AppColors.aqModerate.withOpacity(0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.play_circle_outline,
                          color: AppColors.aqModerate,
                          size:  16,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Text(
                            'Demo mode active — data is simulated',
                            style: TextStyle(
                              color:    AppColors.aqModerate,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: sensor.stopDemoMode,
                          child: const Text(
                            'Stop',
                            style: TextStyle(
                              color:      AppColors.aqModerate,
                              fontSize:   13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                // --------------------------------------------------------
                // SFARSIT BANNER DEMO MODE
                // --------------------------------------------------------

                const SizedBox(height: 32),

                if (data != null) ...[
                  Center(
                    child: ActivityScoreRing(score: data.activityScore),
                  ),
                  const SizedBox(height: 32),

                  // Recommendation card
                  Container(
                    width:   double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color:        AppColors.backgroundCard,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: AppColors.border, width: 0.5),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              color: AppColors.forScore(data.activityScore),
                              size:  20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              AppStrings.todayOutlook,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          data.activityRecommendation,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 16),
                        AirQualityBadge(pm25: data.pm25),
                        const SizedBox(height: 16),

                        // Ask AI button
                        GestureDetector(
                          onTap: () => context.go('/advisor'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: AppColors.primary.withOpacity(0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.auto_awesome,
                                  color: AppColors.accent,
                                  size:  16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Ask AI Advisor for details',
                                  style: TextStyle(
                                    color:      AppColors.accent,
                                    fontSize:   13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  Text(
                    AppStrings.liveReadings,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 16),

                  GridView.count(
                    crossAxisCount:   2,
                    shrinkWrap:       true,
                    physics:          const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing:  12,
                    childAspectRatio: 1.4,
                    children: [
                      SensorCard(
                        label: AppStrings.temperature,
                        value: '${data.temperature.toStringAsFixed(1)}°C',
                        icon:  Icons.thermostat_outlined,
                        color: AppColors.primaryLight,
                      ),
                      SensorCard(
                        label: AppStrings.humidity,
                        value: '${data.humidity.toStringAsFixed(0)}%',
                        icon:  Icons.water_drop_outlined,
                        color: AppColors.accent,
                      ),
                      SensorCard(
                        label: AppStrings.pressure,
                        value: '${data.pressure.toStringAsFixed(0)} hPa',
                        icon:  Icons.compress_outlined,
                        color: AppColors.textSecondary,
                      ),
                      SensorCard(
                        label: AppStrings.lightLevel,
                        value: '${data.lightLux.toStringAsFixed(0)} lux',
                        icon:  Icons.light_mode_outlined,
                        color: const Color(0xFFFFD166),
                      ),
                    ],
                  ),

                ] else ...[
                  const SizedBox(height: 40),
                  Center(
                    child: Column(
                      children: [
                        const Icon(
                          Icons.sensors_off_outlined,
                          color: AppColors.textHint,
                          size:  64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Waiting for sensor data...',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          AppStrings.errorConnection,
                          style: TextStyle(
                            color:    AppColors.textHint,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        TextButton.icon(
                          onPressed: sensor.reconnect,
                          icon:  const Icon(Icons.refresh),
                          label: const Text('Retry connection'),
                        ),
                        const SizedBox(height: 16),

                        // --------------------------------------------------------
                        // LISTA SCENARII DEMO — apare doar cand ESP32 nu e conectat
                        // --------------------------------------------------------
                        const Text(
                          'Or try a demo scenario:',
                          style: TextStyle(
                            color:    AppColors.textHint,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ...demoScenarios.map((scenario) =>
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 24, vertical: 4),
                            child: GestureDetector(
                              onTap: () => sensor.startDemoMode(scenario),
                              child: Container(
                                width:   double.infinity,
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                decoration: BoxDecoration(
                                  color:        AppColors.backgroundCard,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color: AppColors.border, width: 0.5),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      scenario.name,
                                      style: const TextStyle(
                                        color:      AppColors.textPrimary,
                                        fontSize:   14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      scenario.description,
                                      style: const TextStyle(
                                        color:    AppColors.textHint,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        // --------------------------------------------------------
                        // SFARSIT LISTA SCENARII DEMO
                        // --------------------------------------------------------

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}