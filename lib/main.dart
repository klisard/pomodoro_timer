import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/timer_provider.dart';
import 'providers/settings_provider.dart';
import 'providers/history_provider.dart';
import 'services/storage_service.dart';
import 'services/background_timer_service.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Init singletons
  await StorageService.instance.init();
  await BackgroundTimerService.instance.init();
  await NotificationService.instance.init();
  await NotificationService.instance.requestPermissions();

  runApp(const PomodoroApp());
}

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => HistoryProvider()),
        ChangeNotifierProvider(create: (ctx) {
          final timer = TimerProvider();
          final history = ctx.read<HistoryProvider>();
          final settings = ctx.read<SettingsProvider>().settings;

          // Wire timer → history
          timer.onSessionComplete = (record) => history.addSession(record);

          // Apply saved settings
          timer.updateSettings(settings);

          return timer;
        }),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, sp, child) => MaterialApp(
          title: 'Pomodoro Timer',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFFE74C3C),
              brightness: Brightness.dark,
            ),
            useMaterial3: true,
          ),
          home: const HomeScreen(),
        ),
      ),
    );
  }
}
