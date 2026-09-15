import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../core/constants.dart';
import '../../domain/models/models.dart';

/// 仅 Android：在白天/夜晚开始时刻发出本地提醒。
class AndroidDayNightNotifications {
  AndroidDayNightNotifications(this._plugin);

  final FlutterLocalNotificationsPlugin _plugin;
  var _ready = false;

  Future<void> ensureInitialized() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Shanghai'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    _ready = true;
  }

  Future<void> sync(AppSettings settings, {bool requestPermission = true}) async {
    if (kIsWeb) return;
    await ensureInitialized();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await _plugin.cancelAll();
    if (android == null || !settings.notifyDomainSwitch) return;
    final granted = requestPermission
        ? await android.requestNotificationsPermission()
        : await android.areNotificationsEnabled();
    if (granted != true) return;
    await android.createNotificationChannel(
      const AndroidNotificationChannel(
        CaConstants.notificationChannelId,
        '日咖夜酒时段',
        description: '白天与夜晚切换时的本地提醒',
        importance: Importance.defaultImportance,
      ),
    );
    await _schedule(1, settings.dayStartMinutes, '白天开始了', '来杯咖啡，翻翻图鉴。');
    await _schedule(2, settings.nightStartMinutes, '夜晚开始了', '调一杯，打开今夜菜单。');
  }

  Future<void> _schedule(int id, int minutes, String title, String body) async {
    final now = tz.TZDateTime.now(tz.local);
    var when = tz.TZDateTime(tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (!when.isAfter(now)) {
      when = when.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      when,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          CaConstants.notificationChannelId,
          '日咖夜酒时段',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}
