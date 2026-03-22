import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  const NotificationService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _dailyChannel =
      AndroidNotificationChannel(
    'blueprint_daily',
    'Daily Reminders',
    description: 'Daily reminders for morning and evening check-ins',
    importance: Importance.high,
  );

  static Future<void> init() async {
    tz.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings();
    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: (response) {
        // Payload can be used later for deep-link navigation.
      },
    );

    final androidImplementation =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.createNotificationChannel(_dailyChannel);

    if (Platform.isAndroid) {
      await androidImplementation?.requestNotificationsPermission();
    }
  }

  static Future<void> scheduleDailyNotifications(
    String morningTime,
    String eveningTime,
  ) async {
    await _plugin.cancel(1);
    await _plugin.cancel(2);

    final morning = _parseTime(morningTime);
    final evening = _parseTime(eveningTime);

    await _plugin.zonedSchedule(
      1,
      'Good morning 👋',
      'What are your non-negotiables today?',
      _nextInstanceOf(morning),
      _notificationDetails(),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'today_tab',
    );

    await _plugin.zonedSchedule(
      2,
      'Evening check-in 🌙',
      'How many non-negotiables did you complete?',
      _nextInstanceOf(evening),
      _notificationDetails(),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'today_tab',
    );
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  static NotificationDetails _notificationDetails() {
    const android = AndroidNotificationDetails(
      'blueprint_daily',
      'Daily Reminders',
      channelDescription: 'Daily reminders for morning and evening check-ins',
      importance: Importance.high,
      priority: Priority.high,
    );
    const ios = DarwinNotificationDetails();
    return const NotificationDetails(android: android, iOS: ios);
  }

  static TimeOfDay _parseTime(String value) {
    final trimmed = value.trim();

    final regex12 = RegExp(r'^(\d{1,2}):(\d{2})\s*([AaPp][Mm])$');
    final match12 = regex12.firstMatch(trimmed);
    if (match12 != null) {
      var hour = int.parse(match12.group(1)!);
      final minute = int.parse(match12.group(2)!);
      final meridiem = match12.group(3)!.toUpperCase();

      if (meridiem == 'PM' && hour != 12) hour += 12;
      if (meridiem == 'AM' && hour == 12) hour = 0;

      return TimeOfDay(hour: hour, minute: minute);
    }

    final regex24 = RegExp(r'^(\d{1,2}):(\d{2})$');
    final match24 = regex24.firstMatch(trimmed);
    if (match24 != null) {
      final hour = int.parse(match24.group(1)!);
      final minute = int.parse(match24.group(2)!);
      return TimeOfDay(hour: hour, minute: minute);
    }

    return const TimeOfDay(hour: 8, minute: 0);
  }

  static tz.TZDateTime _nextInstanceOf(TimeOfDay time) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );

    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    return scheduled;
  }
}
