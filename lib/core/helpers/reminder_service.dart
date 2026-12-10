import 'dart:convert';

import 'package:bodylab/core/helpers/app_strings.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// User reminder choices, persisted as JSON under
/// [ReminderService.prefsKey]. Times are local wall-clock; the
/// notifications themselves are scheduled on-device only — nothing
/// leaves the phone and there is no push server.
class ReminderSettings {
  const ReminderSettings({
    this.waterEnabled = false,
    this.waterHour = 10,
    this.waterMinute = 0,
    this.weightEnabled = false,
    this.weightWeekday = DateTime.monday,
    this.weightHour = 9,
    this.weightMinute = 0,
  });

  factory ReminderSettings.fromJson(Map<String, dynamic> json) {
    int clampInt(Object? value, int fallback, int min, int max) {
      return value is num ? value.toInt().clamp(min, max).toInt() : fallback;
    }

    return ReminderSettings(
      waterEnabled: json['waterEnabled'] == true,
      waterHour: clampInt(json['waterHour'], 10, 0, 23),
      waterMinute: clampInt(json['waterMinute'], 0, 0, 59),
      weightEnabled: json['weightEnabled'] == true,
      weightWeekday: clampInt(json['weightWeekday'], DateTime.monday, 1, 7),
      weightHour: clampInt(json['weightHour'], 9, 0, 23),
      weightMinute: clampInt(json['weightMinute'], 0, 0, 59),
    );
  }

  final bool waterEnabled;
  final int waterHour;
  final int waterMinute;
  final bool weightEnabled;

  /// [DateTime.monday]..[DateTime.sunday].
  final int weightWeekday;
  final int weightHour;
  final int weightMinute;

  ReminderSettings copyWith({
    bool? waterEnabled,
    int? waterHour,
    int? waterMinute,
    bool? weightEnabled,
    int? weightWeekday,
    int? weightHour,
    int? weightMinute,
  }) {
    return ReminderSettings(
      waterEnabled: waterEnabled ?? this.waterEnabled,
      waterHour: waterHour ?? this.waterHour,
      waterMinute: waterMinute ?? this.waterMinute,
      weightEnabled: weightEnabled ?? this.weightEnabled,
      weightWeekday: weightWeekday ?? this.weightWeekday,
      weightHour: weightHour ?? this.weightHour,
      weightMinute: weightMinute ?? this.weightMinute,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
    'waterEnabled': waterEnabled,
    'waterHour': waterHour,
    'waterMinute': waterMinute,
    'weightEnabled': weightEnabled,
    'weightWeekday': weightWeekday,
    'weightHour': weightHour,
    'weightMinute': weightMinute,
  };
}

/// Pure scheduling math, kept separate from the plugin so tests can
/// pin the rollover rules without a device.
abstract final class ReminderMath {
  /// Next local occurrence of [hour]:[minute] strictly after [now].
  static DateTime nextDaily(DateTime now, int hour, int minute) {
    DateTime candidate = DateTime(now.year, now.month, now.day, hour, minute);
    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Next local [weekday] at [hour]:[minute] strictly after [now].
  static DateTime nextWeekly(DateTime now, int weekday, int hour, int minute) {
    DateTime candidate = nextDaily(now, hour, minute);
    while (candidate.weekday != weekday) {
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }
}

/// Schedules/cancels the two local reminders. Abstracted behind a
/// small interface so widget/unit tests can substitute a fake and
/// never touch the platform plugin.
abstract interface class ReminderScheduler {
  Future<bool> requestPermission();
  Future<void> apply(ReminderSettings settings, AppStrings strings);
}

/// Production scheduler backed by flutter_local_notifications.
/// Inexact alarms are deliberate: a water nudge does not need the
/// exact-alarm permission or its store-policy scrutiny.
class LocalReminderScheduler implements ReminderScheduler {
  LocalReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const int waterNotificationId = 1001;
  static const int weightNotificationId = 1002;

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized) {
      return;
    }
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    _initialized = true;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureInitialized();
      final bool? android = await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      final bool? ios = await _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(badge: false);
      return android ?? ios ?? true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> apply(ReminderSettings settings, AppStrings strings) async {
    await _ensureInitialized();
    final DateTime now = DateTime.now();
    await _plugin.cancel(id: waterNotificationId);
    await _plugin.cancel(id: weightNotificationId);
    if (settings.waterEnabled) {
      await _schedule(
        id: waterNotificationId,
        when: ReminderMath.nextDaily(
          now,
          settings.waterHour,
          settings.waterMinute,
        ),
        title: strings.waterReminderTitle,
        body: strings.waterReminderBody,
        match: DateTimeComponents.time,
      );
    }
    if (settings.weightEnabled) {
      await _schedule(
        id: weightNotificationId,
        when: ReminderMath.nextWeekly(
          now,
          settings.weightWeekday,
          settings.weightHour,
          settings.weightMinute,
        ),
        title: strings.weightReminderTitle,
        body: strings.weightReminderBody,
        match: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> _schedule({
    required int id,
    required DateTime when,
    required String title,
    required String body,
    required DateTimeComponents match,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: tz.TZDateTime.from(when, tz.local),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'bodylab_reminders',
          'BodyLab reminders',
          channelDescription: 'Daily water and weekly weight reminders',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: match,
    );
  }
}

/// Loads/saves [ReminderSettings] and re-applies them through a
/// [ReminderScheduler]. Consumers: Settings screen toggles and
/// main() (re-apply on launch so language changes and reboots keep
/// the reminders correct).
abstract final class ReminderService {
  static const String prefsKey = 'bodylab_reminders_v1';

  static ReminderScheduler scheduler = LocalReminderScheduler();

  static Future<ReminderSettings> load() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? raw = prefs.getString(prefsKey);
      if (raw == null || raw.isEmpty) {
        return const ReminderSettings();
      }
      return ReminderSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ReminderSettings();
    }
  }

  static Future<void> saveAndApply(ReminderSettings settings) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(prefsKey, jsonEncode(settings.toJson()));
    } catch (_) {
      // Best-effort persistence; scheduling below still applies.
    }
    try {
      await scheduler.apply(settings, AppStrings.current);
    } catch (_) {
      // A plugin failure must never crash Settings.
    }
  }

  /// Re-applies saved reminders at launch (no-op when both are off).
  static Future<void> reapplySaved() async {
    final ReminderSettings settings = await load();
    if (!settings.waterEnabled && !settings.weightEnabled) {
      return;
    }
    try {
      await scheduler.apply(settings, AppStrings.current);
    } catch (_) {
      // Best-effort.
    }
  }
}
