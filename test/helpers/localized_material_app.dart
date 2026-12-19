import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/l10n/app_localization_config.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';

Widget localizedMaterialApp({required Widget home, ThemeData? theme}) {
  return MaterialApp(
    theme: theme,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizationConfig.delegates,
    home: home,
  );
}
