import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:flutter/widgets.dart' show LocalizationsDelegate;

import 'app_localizations.dart';

abstract final class AppLocalizationConfig {
  static const delegates = <LocalizationsDelegate<dynamic>>[
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
    ...GlobalCupertinoLocalizations.delegates,
    GlobalWidgetsLocalizations.delegate,
  ];
}
