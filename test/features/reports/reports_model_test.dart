import 'package:flutter_test/flutter_test.dart';
import 'package:task_system_management_frontend/features/reports/models/reports_report.dart';

import 'reports_test_data.dart';

void main() {
  test('parses the response wrapper and typed report fields', () {
    final report = ReportsReport.fromResponse(reportsResponse());

    expect(report.generatedAt, DateTime.parse('2026-12-30T12:30:00+00:00'));
    expect(report.overview.totalTasks, 12);
    expect(report.statusDistribution, hasLength(5));
    expect(report.priorityDistribution, hasLength(4));
    expect(report.completionTrend.first.period, '2026-12-29');
    expect(report.departmentStatistics!.single.completionRate, 36.36);
    expect(report.employeeStatistics.single.employeeName, 'Morgan Employee');
  });

  test('accepts empty arrays and missing optional breakdowns', () {
    final response = reportsResponse(
      includeDepartmentStatistics: false,
      includeEmployeeStatistics: false,
      statusDistribution: [],
      priorityDistribution: [],
      completionTrend: [],
    );
    final report = ReportsReport.fromResponse(response);

    expect(report.statusDistribution, isEmpty);
    expect(report.priorityDistribution, isEmpty);
    expect(report.completionTrend, isEmpty);
    expect(report.departmentStatistics, isNull);
    expect(report.employeeStatistics, isEmpty);
  });

  test('converts integer rates and zero-fills missing status counts', () {
    final response = reportsResponse(completionRate: 37);
    final data = response['data'] as Map<String, dynamic>;
    final departments =
        data['department_statistics'] as List<Map<String, dynamic>>;
    departments.single['status_counts'] = {'completed': 4};

    final report = ReportsReport.fromResponse(response);
    final department = report.departmentStatistics!.single;

    expect(department.completionRate, 37.0);
    expect(
      department.statusCounts.values.where((count) => count == 0).length,
      4,
    );
    expect(department.statusCounts.values.reduce((a, b) => a + b), 4);
  });
}
