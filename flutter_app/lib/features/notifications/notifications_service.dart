import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationsService {
  static final NotificationsService _instance =
      NotificationsService._internal();

  factory NotificationsService() => _instance;

  NotificationsService._internal();

  final notificationsPlugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  //* INITIALIZE
  Future<void> initNotifications() async {
    if (_isInitialized) return;

    // 1. Load the comprehensive database layout mapping
    tz.initializeTimeZones();

    try {
      // 2. Fetch the native wrapper object from the plugin
      final TimezoneInfo locationData =
          await FlutterTimezone.getLocalTimezone();

      // 3. Extract the clean string ("Europe/Zagreb")
      final String currentTimezone = locationData.identifier;

      // 4. Use 'tz.' for both methods to register the location
      tz.setLocalLocation(tz.getLocation(currentTimezone));

      debugPrint("🌎 Timezone successfully matched to: $currentTimezone");
    } catch (e) {
      // Safe emergency backup so your app never crashes on startup
      tz.setLocalLocation(tz.getLocation('UTC'));
      debugPrint("⚠️ Timezone fallback applied to UTC because: $e");
    }

    //* PREPARE ANDROID
    const initSettingsAndroid = AndroidInitializationSettings(
      "@mipmap/ic_launcher",
    );

    const initSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: initSettingsAndroid,
      iOS: initSettingsIOS,
    );

    await notificationsPlugin.initialize(settings: initSettings);

    _isInitialized = true;

    final androidImplementation = notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidImplementation != null) {
      await androidImplementation.requestNotificationsPermission();
      await androidImplementation.requestExactAlarmsPermission();
    }
  }

  //* NOTIFICATION DETAILS
  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        "daily_channel_id",
        "Daily Notifications",
        channelDescription: "Daily Notifications Channel",
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }

  //* CONSOLIDATED SHOW NOTIFICATION WITH PREFERENCES INTERCEPTOR
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    if (!_isInitialized) return;

    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // 👇 SEPARATE INTERCEPTOR LOGIC BY SLOT ID 👇
    if (id == 90) {
      // Global Monthly Budget Block check
      bool globalEnabled = prefs.getBool('budget_alerts_enabled') ?? true;
      if (!globalEnabled) {
        debugPrint("🚫 Global monthly budget notification suppressed by user.");
        return;
      }
    } else if (id == 95) {
      // Category Budget Block check
      bool categoryEnabled = prefs.getBool('category_alerts_enabled') ?? true;
      if (!categoryEnabled) {
        debugPrint("🚫 Category budget notification suppressed by user.");
        return;
      }
    }

    // Display the notification if it passes the filters above
    await notificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _notificationDetails(),
    );
  }

  //* SCHEDULED NOTIFICATION
  Future<void> scheduledNotification({
    int id = 1,
    required String title,
    required String body,
    required int hour,
    required int minute,
  }) async {
    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the time has already passed today, schedule it for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'scheduled_reminders_channel',
      'Scheduled Reminders',
      channelDescription: 'Channel for scheduled task reminders',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await notificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: platformDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );

    debugPrint("📅 Notification Scheduled successfully for $hour:$minute");
  }

  //* IMMEDIATE BUDGET CHECK
  Future<void> checkBudgetAndNotify({
    required double currentSpent,
    required double totalBudget,
    required String budgetName,
  }) async {
    double percentage = (currentSpent / totalBudget) * 100;

    if (percentage >= 90.0) {
      String formattedPercent = percentage.toStringAsFixed(0);

      await showNotification(
        id: 200, // Unique static ID for budget alerts
        title: "⚠️ Budget Warning: $budgetName",
        body: "You have used $formattedPercent% of your limit!",
      );

      debugPrint("🚨 Budget alert triggered locally at $formattedPercent%");
    }
  }

  //* CANCEL ALL
  Future<void> cancelAllNotifications() async {
    await notificationsPlugin.cancelAll();
    debugPrint("🗑️ All notifications cancelled successfully.");
  }
}