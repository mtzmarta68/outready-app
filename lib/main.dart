import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/sensor_provider.dart';
import 'providers/history_provider.dart';
import 'navigation/app_router.dart';
import 'package:outready/services/notification_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationService().initialize();  // ← adaugă această linie
  runApp(const OutReadyApp());
}

class OutReadyApp extends StatelessWidget {
  const OutReadyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) {
            final auth = AuthProvider();
            auth.addListener(() {
              AppRouter.router.refresh();
            });
            return auth;
          },
        ),
        ChangeNotifierProvider(create: (_) {
          final sensor = SensorProvider();
          sensor.initFromSaved();  // incarca IP salvat automat
          return sensor;
        }),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
      ],
      child: MaterialApp.router(
        title:                      'OutReady',
        debugShowCheckedModeBanner: false,
        theme:                      AppTheme.darkTheme,
        routerConfig:               AppRouter.router,
      ),
    );
  }
}