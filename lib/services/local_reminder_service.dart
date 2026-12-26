import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/reminder_model.dart';

/// Abstraction over local notification scheduling so the reminder engine runs
/// natively on Android via `flutter_local_notifications` and can also be
/// deterministically verified in automated unit and widget tests.
abstract class NotificationBackend {
  Future<void> initialize({
    required void Function(String? payload) onNotificationTap,
  });

  Future<String?> getLaunchNotificationPayload();

  Future<bool> areNotificationsEnabled();

  Future<bool> requestPermission();

  Future<bool> canScheduleExactAlarms();

  Future<bool> requestExactAlarmsPermission();

  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
  });

  Future<void> cancelNotification(int id);

  Future<void> cancelAllNotifications();

  Future<List<PendingReminderInfo>> getPendingNotifications();
}

/// Production on-device notification scheduler backed by Android Notification
/// & AlarmManager APIs through `flutter_local_notifications`.
class FlutterLocalNotificationBackend implements NotificationBackend {
  static const String _channelId = 'engiguide_smart_reminders';
  static const String _channelName = 'Smart Study & Deadline Reminders';
  static const String _channelDescription =
      'On-device alerts for assignments, labs, exams, and Exam Sprint sessions.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _tzInitialized = false;

  FlutterLocalNotificationBackend({
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<void> _ensureTimezoneInitialized() async {
    if (_tzInitialized) return;
    tz_data.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fallback by current wall-clock offset if IANA lookup isn't matched.
      final wallClockOffset = DateTime.now().timeZoneOffset;
      tz.Location? matched;
      for (final loc in tz.timeZoneDatabase.locations.values) {
        if (loc.currentTimeZone.offset == wallClockOffset) {
          matched = loc;
          break;
        }
      }
      if (matched != null) {
        tz.setLocalLocation(matched);
      }
    }
    _tzInitialized = true;
  }

  @override
  Future<void> initialize({
    required void Function(String? payload) onNotificationTap,
  }) async {
    await _ensureTimezoneInitialized();
    if (_initialized) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(
        settings: settings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          onNotificationTap(response.payload);
        },
      );

      final androidPlugin =
          _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      await androidPlugin?.createNotificationChannel(
        const AndroidNotificationChannel(
          _channelId,
          _channelName,
          description: _channelDescription,
          importance: Importance.high,
        ),
      );
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationBackend init warning: $e');
    }
  }

  @override
  Future<String?> getLaunchNotificationPayload() async {
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details != null && details.didNotificationLaunchApp) {
        return details.notificationResponse?.payload;
      }
    } catch (e) {
      debugPrint('getLaunchNotificationPayload warning: $e');
    }
    return null;
  }

  @override
  Future<bool> areNotificationsEnabled() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return (await androidPlugin?.areNotificationsEnabled()) ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestPermission() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        if (androidPlugin == null) return false;
        final already = await androidPlugin.areNotificationsEnabled() ?? false;
        if (already) return true;
        final granted = await androidPlugin.requestNotificationsPermission();
        return granted == true;
      }
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin =
            _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
        return (await iosPlugin?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            )) ??
            false;
      }
      return true;
    } catch (e) {
      debugPrint('requestPermission warning: $e');
      return false;
    }
  }

  @override
  Future<bool> canScheduleExactAlarms() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return (await androidPlugin?.canScheduleExactNotifications()) ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> requestExactAlarmsPermission() async {
    try {
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin =
            _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        return (await androidPlugin?.requestExactAlarmsPermission()) ?? false;
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
  }) async {
    await _ensureTimezoneInitialized();
    if (!scheduledAt.isAfter(DateTime.now())) {
      return false;
    }

    // Cancel any existing notification with the same stable ID before scheduling
    // the updated reminder so edits cleanly replace old triggers on Android.
    await cancelNotification(id);

    final tzScheduled = tz.TZDateTime.from(scheduledAt, tz.local);
    final androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.public,
      styleInformation: BigTextStyleInformation(body),
    );
    final notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: const DarwinNotificationDetails(presentAlert: true, presentSound: true),
    );

    final canExact = await canScheduleExactAlarms();
    final preferredMode =
        canExact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle;

    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzScheduled,
        notificationDetails: notificationDetails,
        androidScheduleMode: preferredMode,
        payload: payload,
      );
      return true;
    } catch (e) {
      if (preferredMode == AndroidScheduleMode.exactAllowWhileIdle) {
        try {
          await _plugin.zonedSchedule(
            id: id,
            title: title,
            body: body,
            scheduledDate: tzScheduled,
            notificationDetails: notificationDetails,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
            payload: payload,
          );
          return true;
        } catch (e2) {
          debugPrint('zonedSchedule fallback error: $e2');
        }
      } else {
        debugPrint('zonedSchedule error: $e');
      }
      return false;
    }
  }

  @override
  Future<void> cancelNotification(int id) async {
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      debugPrint('cancelNotification warning: $e');
    }
  }

  @override
  Future<void> cancelAllNotifications() async {
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAllNotifications warning: $e');
    }
  }

  @override
  Future<List<PendingReminderInfo>> getPendingNotifications() async {
    try {
      final pending = await _plugin.pendingNotificationRequests();
      return pending
          .map(
            (p) => PendingReminderInfo(
              id: p.id,
              title: p.title,
              body: p.body,
              payload: p.payload,
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }
}

/// Deterministic in-memory notification backend for fast unit and integration
/// tests without native platform channels.
class InMemoryNotificationBackend implements NotificationBackend {
  bool permissionGranted;
  bool exactAlarmsGranted;
  int permissionRequestCount = 0;
  int cancelAllCount = 0;
  final List<int> cancelledIds = [];
  final Map<int, PendingReminderInfo> scheduled = {};
  String? _launchPayload;
  void Function(String? payload)? _onNotificationTap;

  InMemoryNotificationBackend({
    this.permissionGranted = true,
    this.exactAlarmsGranted = true,
    String? launchPayload,
  }) : _launchPayload = launchPayload;

  @override
  Future<void> initialize({
    required void Function(String? payload) onNotificationTap,
  }) async {
    _onNotificationTap = onNotificationTap;
  }

  void setLaunchPayload(String? payload) {
    _launchPayload = payload;
  }

  void simulateNotificationTap(int id) {
    final item = scheduled[id];
    _onNotificationTap?.call(item?.payload);
  }

  void simulateTapPayload(String? payload) {
    _onNotificationTap?.call(payload);
  }

  @override
  Future<String?> getLaunchNotificationPayload() async => _launchPayload;

  @override
  Future<bool> areNotificationsEnabled() async => permissionGranted;

  @override
  Future<bool> requestPermission() async {
    permissionRequestCount++;
    return permissionGranted;
  }

  @override
  Future<bool> canScheduleExactAlarms() async => exactAlarmsGranted;

  @override
  Future<bool> requestExactAlarmsPermission() async => exactAlarmsGranted;

  @override
  Future<bool> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    required String payload,
  }) async {
    if (!permissionGranted) return false;
    if (!scheduledAt.isAfter(DateTime.now())) return false;
    // Replacing replaces any previous notification with same stable ID.
    scheduled[id] = PendingReminderInfo(
      id: id,
      title: title,
      body: body,
      payload: payload,
      scheduledAt: scheduledAt,
    );
    return true;
  }

  @override
  Future<void> cancelNotification(int id) async {
    cancelledIds.add(id);
    scheduled.remove(id);
  }

  @override
  Future<void> cancelAllNotifications() async {
    cancelAllCount++;
    scheduled.clear();
  }

  @override
  Future<List<PendingReminderInfo>> getPendingNotifications() async {
    return scheduled.values.toList();
  }
}
