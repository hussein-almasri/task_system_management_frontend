import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class LocalePreferenceStore {
  Future<String?> readLocale();
  Future<void> writeLocale(String languageCode);
}

class LocaleController extends ChangeNotifier {
  LocaleController({
    required this._preferenceStore,
    Locale? deviceLocale,
  }) : _locale = _supportedLocale(deviceLocale ?? _deviceLocale());

  static const supportedLocales = <Locale>[Locale('en'), Locale('ar')];
  static const _supportedLanguageCodes = {'en', 'ar'};

  final LocalePreferenceStore _preferenceStore;
  Locale _locale;
  Locale get locale => _locale;

  static Locale _deviceLocale() {
    final locales = WidgetsBinding.instance.platformDispatcher.locales;
    for (final locale in locales) {
      if (_supportedLanguageCodes.contains(locale.languageCode)) {
        return Locale(locale.languageCode);
      }
    }
    return const Locale('en');
  }

  static Locale _supportedLocale(Locale locale) =>
      _supportedLanguageCodes.contains(locale.languageCode)
      ? Locale(locale.languageCode)
      : const Locale('en');

  Future<void> restore() async {
    try {
      final savedLanguage = await _preferenceStore.readLocale();
      if (savedLanguage != null &&
          _supportedLanguageCodes.contains(savedLanguage)) {
        final restored = Locale(savedLanguage);
        if (_locale != restored) {
          _locale = restored;
          notifyListeners();
        }
      }
    } catch (error) {
      debugPrint('Could not restore language preference: $error');
    }
  }

  Future<void> setLocale(Locale locale) async {
    final supported = _supportedLocale(locale);
    if (_locale != supported) {
      _locale = supported;
      notifyListeners();
    }
    try {
      await _preferenceStore.writeLocale(supported.languageCode);
    } catch (error) {
      debugPrint('Could not save language preference: $error');
    }
  }
}

class SecureLocalePreferenceStore implements LocalePreferenceStore {
  SecureLocalePreferenceStore(this.storage);

  final FlutterSecureStorage storage;
  static const _key = 'app_locale';

  @override
  Future<String?> readLocale() => storage.read(key: _key);

  @override
  Future<void> writeLocale(String languageCode) =>
      storage.write(key: _key, value: languageCode);
}

class MemoryLocalePreferenceStore implements LocalePreferenceStore {
  String? value;

  @override
  Future<String?> readLocale() async => value;

  @override
  Future<void> writeLocale(String languageCode) async => value = languageCode;
}
