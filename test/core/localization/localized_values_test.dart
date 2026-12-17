import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/auth/models/auth_user.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/tasks/models/task.dart';
import 'package:task_system_management_frontend/features/users/models/managed_user.dart';
import 'package:task_system_management_frontend/l10n/app_localizations.dart';
import 'package:task_system_management_frontend/l10n/app_localizations_ar.dart';
import 'package:task_system_management_frontend/l10n/app_localizations_en.dart';
import 'package:task_system_management_frontend/l10n/localized_values.dart';

void main() {
  test('English and Arabic catalogs localize API enum display values', () {
    final english = AppLocalizationsEn();
    final arabic = AppLocalizationsAr();

    expect(english.taskStatus(TaskStatus.inProgress), 'In progress');
    expect(arabic.taskStatus(TaskStatus.inProgress), 'قيد التنفيذ');
    expect(arabic.taskPriority(TaskPriority.urgent), 'عاجلة');
    expect(arabic.appRole(AppRole.departmentManager), 'مدير القسم');
    expect(arabic.userStatus(UserStatus.inactive), 'غير نشط');
    expect(arabic.reportInterval(ReportInterval.week), 'أسبوع');
  });

  testWidgets('Arabic app text keeps mixed Latin identifiers readable', (
    tester,
  ) async {
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('ar'),
        delegates: AppLocalizations.localizationsDelegates,
        child: const Directionality(
          textDirection: TextDirection.rtl,
          child: Text('Task #125 - مراجعة التقرير'),
        ),
      ),
    );

    expect(find.text('Task #125 - مراجعة التقرير'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
