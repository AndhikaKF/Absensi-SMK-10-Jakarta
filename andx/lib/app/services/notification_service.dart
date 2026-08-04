import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter_timezone/flutter_timezone.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Inisialisasi Timezone
    tz.initializeTimeZones();
    if (!kIsWeb && !Platform.isWindows && !Platform.isLinux) {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    }

    // Pengaturan Android
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // v22 pakai named parameter "settings:"
    await flutterLocalNotificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        // Aksi ketika notifikasi diklik
      },
    );

    // Minta Izin untuk Android 13+
    if (!kIsWeb && Platform.isAndroid) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestExactAlarmsPermission();
    }
  }

  // Notifikasi Detail
  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'attendance_reminders',
        'Pengingat Absensi',
        channelDescription: 'Notifikasi untuk mengingatkan waktu absensi',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
    );
  }

  /// Tampilkan notifikasi langsung (immediate) — v22 pakai named params
  Future<void> showNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await flutterLocalNotificationsPlugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _notificationDetails(),
    );
  }

  /// Jadwalkan notifikasi di waktu tertentu — v22 pakai named params
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
  }) async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: scheduledDate,
      notificationDetails: _notificationDetails(),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Batalkan semua notifikasi yang terjadwal
  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Batalkan notifikasi spesifik berdasarkan id — v22 pakai named param
  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id: id);
  }

  /// Smart Schedule based on server config
  Future<void> scheduleSmartNotifications(Map<String, dynamic> notificationData) async {
    // Batalkan semua notif lama
    await cancelAllNotifications();

    final config = notificationData['notification_config'];
    if (config == null) return;

    final shouldNotifyMorning = notificationData['should_notify_morning'] ?? false;
    final shouldNotifyEvening = notificationData['should_notify_evening'] ?? false;

    // Cek Hari (Berdasarkan config school_days dan holidays)
    final now = DateTime.now();
    final todayWeekday = now.weekday; // 1 = Mon, 7 = Sun
    
    // Default school days = Mon - Fri (1..5)
    List<dynamic> schoolDays = config['school_days'] ?? [1, 2, 3, 4, 5];
    if (!schoolDays.contains(todayWeekday)) {
      return; // Not a school day
    }

    // Check holiday
    List<dynamic> holidays = config['holidays'] ?? [];
    String todayStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
    if (holidays.contains(todayStr)) {
      return; // Holiday
    }

    // --- Notifikasi Absen Pagi (Berdasarkan Config) ---
    if (config['morning_enabled'] == true && shouldNotifyMorning) {
      if (config['morning_reminder_1'] != null) {
        await _scheduleReminder(1, '⏰ Waktu Absensi Masuk', 'Selamat pagi! Jangan lupa melakukan absensi masuk sebelum pukul 06:30 WIB.', config['morning_reminder_1']);
      }
      if (config['morning_reminder_2'] != null) {
        await _scheduleReminder(2, '⚠️ Belum Absen Masuk?', 'Anda belum melakukan absensi masuk hari ini. Segera lakukan absensi sebelum waktu berakhir.', config['morning_reminder_2']);
      }
      if (config['morning_reminder_3'] != null) {
        await _scheduleReminder(3, '🚨 Absensi Hampir Ditutup!', 'Absensi masuk akan ditutup dalam 5 menit.', config['morning_reminder_3']);
      }
    }

    // --- Notifikasi Absen Pulang (Berdasarkan Config) ---
    if (config['evening_enabled'] == true && shouldNotifyEvening) {
      if (config['evening_reminder_1'] != null) {
        await _scheduleReminder(4, '🏠 Absensi Pulang Dibuka', 'Absensi pulang telah dibuka. Silakan lakukan absensi sebelum meninggalkan sekolah.', config['evening_reminder_1']);
      }
      if (config['evening_reminder_2'] != null) {
        await _scheduleReminder(5, '⚠️ Peringatan Absen Pulang', 'Anda belum melakukan absensi pulang. Silakan lakukan absensi sebelum pukul 17:00 WIB.', config['evening_reminder_2']);
      }
      if (config['evening_reminder_3'] != null) {
        await _scheduleReminder(6, '🚨 Absensi Hampir Ditutup!', 'Absensi pulang akan ditutup dalam 5 menit.', config['evening_reminder_3']);
      }
    }
  }

  Future<void> _scheduleReminder(int id, String title, String body, String timeStr) async {
    final parts = timeStr.split(':');
    if (parts.length == 2) {
      final hour = int.tryParse(parts[0]);
      final minute = int.tryParse(parts[1]);
      if (hour != null && minute != null) {
        final scheduledDate = _nextInstanceOfTime(hour, minute);
        // Only schedule if the time is today (not tomorrow)
        if (scheduledDate.day == tz.TZDateTime.now(tz.local).day) {
          await scheduleNotification(
            id: id,
            title: title,
            body: body,
            scheduledDate: scheduledDate,
          );
        }
      }
    }
  }

  /// Smart Cancel: Batalkan notifikasi pagi jika sudah absen masuk
  Future<void> cancelMorningNotifications() async {
    await cancelNotification(1);
    await cancelNotification(2);
    await cancelNotification(3);
  }

  /// Smart Cancel: Batalkan notifikasi pulang jika sudah absen pulang
  Future<void> cancelEveningNotifications() async {
    await cancelNotification(4);
    await cancelNotification(5);
    await cancelNotification(6);
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
