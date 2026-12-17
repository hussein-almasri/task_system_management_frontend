import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:task_system_management_frontend/core/theme/app_theme.dart';
import 'package:task_system_management_frontend/core/widgets/app_design_components.dart';

void main() {
  testWidgets('status and priority badges keep their labels visible', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: const Scaffold(
          body: Wrap(
            children: [
              AppStatusBadge(
                label: 'In progress',
                tone: AppTaskStatusTone.inProgress,
              ),
              AppPriorityBadge(
                label: 'Urgent priority',
                tone: AppTaskPriorityTone.urgent,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('In progress'), findsOneWidget);
    expect(find.text('Urgent priority'), findsOneWidget);
  });

  testWidgets('empty and error states invoke their actions', (tester) async {
    var clearCalls = 0;
    var retryCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppEmptyState(
            title: 'No tasks match these filters.',
            actionLabel: 'Clear filters',
            onAction: () => clearCalls++,
          ),
        ),
      ),
    );

    expect(find.text('No tasks match these filters.'), findsOneWidget);
    await tester.tap(find.text('Clear filters'));
    expect(clearCalls, 1);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: AppErrorState(
            message: 'Tasks could not be loaded.',
            onRetry: () => retryCalls++,
          ),
        ),
      ),
    );

    expect(find.text('Tasks could not be loaded.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(retryCalls, 1);
  });
}
