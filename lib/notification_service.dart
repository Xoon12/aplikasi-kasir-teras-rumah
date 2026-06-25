import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notif =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);
    await _notif.initialize(
      settings,
      onDidReceiveNotificationResponse: null,
    );
  }

  static Future<void> tampilkanNotifikasi({
    required String judul,
    required String isi,
  }) async {
    const android = AndroidNotificationDetails(
      'teras_rumah_channel',
      'Teras Rumah',
      channelDescription: 'Notifikasi aplikasi kasir Teras Rumah',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );
    const ios = DarwinNotificationDetails();
    const detail = NotificationDetails(android: android, iOS: ios);
    await _notif.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      judul,
      isi,
      detail,
    );
  }
}