import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'generated/wasla_strings.dart';

extension WaslaText on BuildContext {
  WaslaStrings get strings => WaslaStrings.of(this);
}

const languageNames = {
  'ar': 'العربية',
  'en': 'English',
  'es': 'Español',
  'fr': 'Français',
  'zh': '简体中文',
};
final appLanguage = AppLanguage();

class AppLanguage extends ValueNotifier<Locale> {
  AppLanguage() : super(const Locale('ar'));
  static const _storage = FlutterSecureStorage();
  Future<void> _pending = Future.value();
  WaslaStrings get strings => lookupWaslaStrings(value);

  Future<void> restore() async {
    try {
      final saved = await _storage.read(key: 'interface-language');
      if (languageNames.containsKey(saved)) value = Locale(saved!);
    } on PlatformException {
      /* Arabic is the upgrade default. */
    }
    await _syncNative();
  }

  Future<void> select(String code) {
    if (!languageNames.containsKey(code)) return Future.value();
    value = Locale(code);
    final task = _pending.then((_) async {
      await _storage.write(key: 'interface-language', value: code);
      await _syncNative();
    });
    _pending = task.catchError((Object _) {});
    return task;
  }

  Future<void> _syncNative() async {
    final t = strings;
    if (Platform.isAndroid) {
      await const MethodChannel('app.wasla/phone')
          .invokeMethod('setLanguage', {'code': value.languageCode});
    } else if (Platform.isWindows) {
      await const MethodChannel('app.wasla/notifications')
          .invokeMethod('setLabels', {
            'open': t.trayOpen,
            'share': t.sendWithWasla,
            'exit': t.trayExit,
            'title': t.bgTitle,
            'hint': t.trayHint,
          });
    }
  }
}
