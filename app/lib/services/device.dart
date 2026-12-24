import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'services.dart';

/// The phone's own British English voice.
class DeviceSpeech implements Speech {
  FlutterTts? _tts;

  @override
  Future<void> say(String english) async {
    try {
      var tts = _tts;
      if (tts == null) {
        tts = _tts = FlutterTts();
        if (defaultTargetPlatform == TargetPlatform.iOS) {
          await tts.setIosAudioCategory(IosTextToSpeechAudioCategory.playback, [IosTextToSpeechAudioCategoryOptions.duckOthers]);
        }
        await tts.setLanguage('en-GB');
        await tts.setSpeechRate(.45);
      }
      await tts.stop();
      await tts.speak(english);
    } catch (e) {
      debugPrint('speech unavailable: $e');
    }
  }
}

class DeviceFiles implements Files {
  static const _maxBytes = 32 * 1024 * 1024;

  @override
  Future<void> share(String name, String text, Rect? from) => SharePlus.instance.share(ShareParams(
        files: [XFile.fromData(utf8.encode(text), mimeType: 'application/json', name: name)],
        fileNameOverrides: [name],
        sharePositionOrigin: from,
      ));

  @override
  Future<String?> open() async {
    try {
      // Cloud drives often lose the JSON type, so plain and unknown files are offered too; the content is checked anyway.
      final f = await openFile(acceptedTypeGroups: const [
        XTypeGroup(label: 'Yedek', extensions: ['json'], mimeTypes: ['application/json', 'text/plain', 'application/octet-stream'], uniformTypeIdentifiers: ['public.json', 'public.plain-text']),
      ]);
      if (f == null) return null;
      if (await f.length() > _maxBytes) throw const AppError('Bu dosya bir yedek için çok büyük.', 'This file is too big for a backup.');
      return utf8.decode(await f.readAsBytes());
    } on AppError {
      rethrow;
    } catch (e) {
      debugPrint('file not readable: $e');
      throw const AppError('Dosya okunamadı.', 'The file could not be read.');
    }
  }

  @override
  Future<Uint8List?> pickImage() async {
    try {
      final f = await openFile(acceptedTypeGroups: const [
        XTypeGroup(
          label: 'Görsel',
          extensions: ['png', 'jpg', 'jpeg', 'webp', 'heic'],
          mimeTypes: ['image/png', 'image/jpeg', 'image/webp', 'image/heic'],
          uniformTypeIdentifiers: ['public.image'],
        ),
      ]);
      if (f == null) return null;
      if (await f.length() > 8 * 1024 * 1024) throw const AppError('Görsel 8 MB\'dan küçük olmalı.', 'The picture must be under 8 MB.');
      return await f.readAsBytes();
    } on AppError {
      rethrow;
    } catch (e) {
      debugPrint('image not readable: $e');
      throw const AppError('Görsel açılamadı.', 'The picture could not be opened.');
    }
  }
}

class DeviceReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  Future<void>? _ready;

  Future<void> _init() => _ready ??= () async {
        tzdata.initializeTimeZones();
        try {
          tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
        } catch (_) {
          tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
        }
        await _plugin.initialize(
          settings: const InitializationSettings(
            android: AndroidInitializationSettings('ic_notification'),
            iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
          ),
        );
      }();

  @override
  Future<bool> askPermission() async {
    await _init();
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      return await _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()?.requestPermissions(alert: true, sound: true) ?? false;
    }
    return await _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> schedule(List<DateTime> times, {required bool english}) async {
    try {
      await _init();
      await _plugin.cancelAllPendingNotifications();
      for (final (i, t) in times.indexed) {
        await _plugin.zonedSchedule(
          id: i,
          title: english ? 'Your words for today are ready' : 'Bugünkü kelimelerin hazır',
          body: english ? 'You can finish them in a few minutes.' : 'Birkaç dakikada tamamlayabilirsin.',
          scheduledDate: tz.TZDateTime(tz.local, t.year, t.month, t.day, t.hour, t.minute),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails('daily', english ? 'Daily reminder' : 'Günlük hatırlatma', channelDescription: english ? 'At most one reminder a day, at the time you choose' : 'Seçtiğin saatte günde en çok bir hatırlatma'),
            iOS: const DarwinNotificationDetails(),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('reminders unavailable: $e');
    }
  }
}

/// Pushes daily progress and word of the day to native Android/iOS home screen widgets.
class DeviceHomeWidget implements HomeWidget {
  static const _channel = MethodChannel('app.dilsinavihazirlik/widget');

  @override
  Future<void> update({
    required List<WidgetDay> days,
    required String exam,
    required int lasting,
    required String iconId,
    required bool english,
  }) async {
    try {
      await _channel.invokeMethod<void>('update', {
        'days': jsonEncode([for (final d in days) {'day': d.day, 'done': d.done, 'goal': d.goal, 'streak': d.streak, 'word': d.word, 'meaning': d.meaning}]),
        'exam': exam,
        'lasting': lasting,
        'iconId': iconId,
        'english': english,
      });
    } on MissingPluginException {
      // Widget bridge not attached (e.g. desktop tests).
    } catch (e) {
      debugPrint('widget update unavailable: $e');
    }
  }
}

/// Switches the native iOS alternate icon or Android launcher activity-alias.
class DeviceAppIconSwitcher implements AppIconSwitcher {
  static const _channel = MethodChannel('app.dilsinavihazirlik/app_icon');

  @override
  Future<bool> setIcon(String id) async {
    try {
      return await _channel.invokeMethod<bool>('setIcon', {'id': id}) ?? false;
    } on MissingPluginException {
      return false;
    } catch (e) {
      debugPrint('app icon switch unavailable: $e');
      return false;
    }
  }
}
