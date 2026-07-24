import 'dart:developer';
import 'package:get/get_state_manager/src/rx_flutter/rx_disposable.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:prayer_message/utils/time_utils.dart';

class NotificationService extends GetxService {
  FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  Future<void> requestPermission() async {
    final androidImpl = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImpl != null) {
      await androidImpl.requestNotificationsPermission();
    }
  }

  Future<NotificationService> initializeNotification() async {
    await requestPermission();
    tz.initializeTimeZones();
    AndroidInitializationSettings initializationSettingsAndroid =
        const AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        );
    InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );
    flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) async {
        log("clicked on notifications");
      },
    );
    return this;
  }

  void showNotifications(String id, String body) {
    AndroidNotificationDetails androidNotificationDetails =
        const AndroidNotificationDetails("channelId", "channelName");
    NotificationDetails notificationDetails = NotificationDetails(
      android: androidNotificationDetails,
    );
    flutterLocalNotificationsPlugin.show(
      int.parse(id),
      "Namaz Time",
      body,
      notificationDetails,
    );
  }

  void scheduleNotifications() async {
    final androidImpl = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidImpl != null) {
      bool? permission = await androidImpl.requestExactAlarmsPermission();
      if (permission == true) {
        log("Permission granted");
      } else {
        log("Permission denied");
      }
    }
    var now = tz.TZDateTime.now(
      tz.getLocation("Asia/Karachi"),
    ).add(const Duration(seconds: 5));
    try {
      await flutterLocalNotificationsPlugin.zonedSchedule(
        0,
        'scheduled title',
        'scheduled body',
        now,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'your channel id',
            'your channel name',
            channelDescription: 'your channel description',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      log("Success");
    } catch (e) {
      log("Error: $e");
    }
  }

  Future<void> schedulePrayerNotification(
    String prayerName,
    String prayerTimeStr,
  ) async {
    try {
      final prayerDateTime = TimeUtils.convertToDateTime(prayerTimeStr);
      final notificationTime = prayerDateTime.subtract(const Duration(minutes: 15));

      if (notificationTime.isAfter(DateTime.now())) {
        await flutterLocalNotificationsPlugin.zonedSchedule(
          prayerName.hashCode,
          'Prayer Time Reminder',
          '$prayerName prayer time will be in 15 minutes',
          tz.TZDateTime.from(notificationTime, tz.local),
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'prayer_channel',
              'Prayer Notifications',
              channelDescription: 'Notifications for prayer times',
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        );
      }
    } catch (e) {
      log("Error scheduling prayer notification: $e");
    }
  }
}

