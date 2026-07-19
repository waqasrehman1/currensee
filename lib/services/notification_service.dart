import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import 'currency_service.dart';
import 'database_service.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final dbService = DatabaseService();
      final currencyService = CurrencyService();
      final notifications = FlutterLocalNotificationsPlugin();

      // Ensure notifications are initialized in background
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await notifications.initialize(initSettings);

      final activeAlerts = await dbService.getActiveAlerts();

      for (final alert in activeAlerts) {
        try {
          final currentRate = await currencyService.getExchangeRate(
            alert.fromCurrency,
            alert.toCurrency,
          );

          bool shouldAlert = false;
          if (alert.isGreater && currentRate >= alert.targetRate) {
            shouldAlert = true;
          } else if (!alert.isGreater && currentRate <= alert.targetRate) {
            shouldAlert = true;
          }

          if (shouldAlert) {
            // Show Notification
            const androidDetails = AndroidNotificationDetails(
              'rate_alerts_channel',
              'Rate Alerts',
              channelDescription: 'Notifications for exchange rate alerts',
              importance: Importance.high,
              priority: Priority.high,
            );
            const details = NotificationDetails(android: androidDetails);

            await notifications.show(
              alert.id.hashCode,
              'Rate Alert Triggered!',
              '1 ${alert.fromCurrency} is now ${currentRate.toStringAsFixed(4)} ${alert.toCurrency}',
              details,
            );

            // Disable alert after triggering
            if (alert.id != null) {
              await dbService.toggleAlert(alert.id!, false);
            }
          }
        } catch (e) {
          // Continue to next alert if one fails
          print('Failed to check rate for alert: $e');
        }
      }
      return Future.value(true);
    } catch (err) {
      print('Background task error: $err');
      return Future.value(false);
    }
  });
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();

  factory NotificationService() {
    return _instance;
  }

  NotificationService._internal();

  Future<void> initialize() async {
    // Initialize Local Notifications
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    
    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );

    // Request permissions (Android 13+)
    _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission();

    // Initialize WorkManager
    Workmanager().initialize(
      callbackDispatcher,
      isInDebugMode: false,
    );
  }

  /// Start checking rates in background
  void startBackgroundCheck() {
    Workmanager().registerPeriodicTask(
      'rate_check_task_id',
      'rate_check_task',
      frequency: const Duration(minutes: 15),
      constraints: Constraints(
        networkType: NetworkType.connected,
      ),
    );
  }

  /// Test notification
  Future<void> showTestNotification() async {
    const androidDetails = AndroidNotificationDetails(
      'rate_alerts_channel',
      'Rate Alerts',
      channelDescription: 'Notifications for exchange rate alerts',
      importance: Importance.max,
      priority: Priority.max,
    );
    const details = NotificationDetails(android: androidDetails);

    await _notifications.show(
      0,
      'Notifications Active',
      'You will be notified when your target rates are reached.',
      details,
    );
  }
}
