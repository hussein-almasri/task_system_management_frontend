import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/core/errors/app_exception.dart';
import 'package:task_system_management_frontend/features/reports/data/reports_repository.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_filters.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';
import 'package:task_system_management_frontend/features/reports/state/reports_controller.dart';

import 'reports_test_data.dart';

void main() {
  test('publishes loading and success states', () async {
    final completer = Completer<ReportsReport>();
    final repository = _FakeReportsRepository(pending: completer.future);
    final controller = ReportsController(
      repository,
      initialFilters: const ReportsFilters(),
    );

    final load = controller.load();
    expect(controller.state.status, ReportsStatus.loading);
    completer.complete(ReportsReport.fromResponse(reportsResponse()));
    await load;

    expect(controller.state.status, ReportsStatus.loaded);
    expect(controller.state.report!.overview.totalTasks, 12);
    expect(repository.calls, 1);
    controller.dispose();
  });

  test('shows an error and retry loads successfully', () async {
    final repository = _FakeReportsRepository(
      error: const ApiException('Service unavailable.', statusCode: 503),
    );
    final controller = ReportsController(
      repository,
      initialFilters: const ReportsFilters(),
    );

    await controller.load();
    expect(controller.state.status, ReportsStatus.error);
    expect(controller.state.errorMessage, 'Service unavailable.');

    repository.error = null;
    await controller.load();

    expect(controller.state.status, ReportsStatus.loaded);
    expect(repository.calls, 2);
    controller.dispose();
  });

  test(
    'applies filters on request and reset restores the role defaults',
    () async {
      final initialFilters = const ReportsFilters(departmentId: 4);
      final repository = _FakeReportsRepository();
      final controller = ReportsController(
        repository,
        initialFilters: initialFilters,
      );
      await controller.load();
      final updatedFilters = initialFilters.copyWith(employeeId: 9);

      await controller.applyFilters(updatedFilters);

      expect(repository.lastFilters!.employeeId, 9);
      expect(controller.state.filters.employeeId, 9);

      await controller.resetFilters();

      expect(repository.lastFilters!.departmentId, 4);
      expect(repository.lastFilters!.employeeId, isNull);
      expect(controller.state.filters.sameAs(initialFilters), isTrue);
      expect(repository.calls, 3);
      controller.dispose();
    },
  );

  test(
    'does not request again when the applied filters have not changed',
    () async {
      final filters = const ReportsFilters();
      final repository = _FakeReportsRepository();
      final controller = ReportsController(repository, initialFilters: filters);
      await controller.load();

      await controller.applyFilters(const ReportsFilters());

      expect(repository.calls, 1);
      controller.dispose();
    },
  );
}

class _FakeReportsRepository implements ReportsRepository {
  _FakeReportsRepository({this.error, this.pending});

  Object? error;
  final Future<ReportsReport>? pending;
  int calls = 0;
  ReportsFilters? lastFilters;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) {
    calls++;
    lastFilters = filters;
    if (pending != null) {
      return pending!;
    }
    if (error != null) {
      return Future.error(error!);
    }
    return Future.value(ReportsReport.fromResponse(reportsResponse()));
  }
}
