import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/localization/locale_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses Arabic when the device language is Arabic', () {
    final controller = LocaleController(
      preferenceStore: MemoryLocalePreferenceStore(),
      deviceLocale: const Locale('ar', 'SA'),
    );
    expect(controller.locale, const Locale('ar'));
    controller.dispose();
  });

  test('uses English when the device language is unsupported', () {
    final controller = LocaleController(
      preferenceStore: MemoryLocalePreferenceStore(),
      deviceLocale: const Locale('fr', 'FR'),
    );
    expect(controller.locale, const Locale('en'));
    controller.dispose();
  });

  test(
    'manual choice persists and takes precedence over device locale',
    () async {
      final store = MemoryLocalePreferenceStore();
      final firstLaunch = LocaleController(
        preferenceStore: store,
        deviceLocale: const Locale('en', 'US'),
      );
      var notifications = 0;
      firstLaunch.addListener(() => notifications++);

      await firstLaunch.setLocale(const Locale('ar'));
      expect(firstLaunch.locale, const Locale('ar'));
      expect(store.value, 'ar');
      expect(notifications, 1);
      firstLaunch.dispose();

      final nextLaunch = LocaleController(
        preferenceStore: store,
        deviceLocale: const Locale('en', 'US'),
      );
      await nextLaunch.restore();
      expect(nextLaunch.locale, const Locale('ar'));
      nextLaunch.dispose();
    },
  );

  test(
    'unsupported saved preference falls back to detected device language',
    () async {
      final store = MemoryLocalePreferenceStore()..value = 'fr';
      final controller = LocaleController(
        preferenceStore: store,
        deviceLocale: const Locale('ar'),
      );
      await controller.restore();
      expect(controller.locale, const Locale('ar'));
      controller.dispose();
    },
  );
}
