Map<String, dynamic> reportsResponse({
  bool includeDepartmentStatistics = true,
  bool includeEmployeeStatistics = true,
  List<Map<String, dynamic>>? statusDistribution,
  List<Map<String, dynamic>>? priorityDistribution,
  List<Map<String, dynamic>>? completionTrend,
  Object completionRate = 36.36,
}) {
  final data = <String, dynamic>{
    'filters_applied': {
      'from': null,
      'to': null,
      'department_id': null,
      'employee_id': null,
      'status': null,
      'priority': null,
      'interval': 'day',
      'snapshot_range': 'all_time',
      'trend_from': '2026-12-01',
      'trend_to': '2026-12-30',
      'overdue_as_of': '2026-12-30',
      'timezone': 'UTC',
    },
    'generated_at': '2026-12-30T12:30:00+00:00',
    'overview': {
      'total_tasks': 12,
      'completed_tasks': 4,
      'pending_tasks': 3,
      'in_progress_tasks': 2,
      'on_hold_tasks': 1,
      'cancelled_tasks': 2,
      'overdue_tasks': 1,
    },
    'status_distribution':
        statusDistribution ??
        [
          {'status': 'pending', 'count': 3},
          {'status': 'in_progress', 'count': 2},
          {'status': 'on_hold', 'count': 1},
          {'status': 'completed', 'count': 4},
          {'status': 'cancelled', 'count': 2},
        ],
    'priority_distribution':
        priorityDistribution ??
        [
          {'priority': 'low', 'count': 2},
          {'priority': 'medium', 'count': 4},
          {'priority': 'high', 'count': 3},
          {'priority': 'urgent', 'count': 3},
        ],
    'completion_trend':
        completionTrend ??
        [
          {'period': '2026-12-29', 'completion_count': 2},
          {'period': '2026-12-30', 'completion_count': 1},
        ],
    'employee_statistics': [
      {
        'employee_id': 9,
        'employee_name': 'Morgan Employee',
        'assigned_task_count': 5,
        'status_counts': {
          'pending': 1,
          'in_progress': 1,
          'on_hold': 0,
          'completed': 2,
          'cancelled': 1,
        },
        'overdue_assigned_tasks': 1,
        'responsible_task_count': 2,
      },
    ],
  };
  if (includeDepartmentStatistics) {
    data['department_statistics'] = [
      {
        'department_id': 4,
        'department_name': 'Operations',
        'total_tasks': 12,
        'status_counts': {
          'pending': 3,
          'in_progress': 2,
          'on_hold': 1,
          'completed': 4,
          'cancelled': 2,
        },
        'overdue_tasks': 1,
        'completion_rate': completionRate,
      },
    ];
  }
  if (!includeEmployeeStatistics) {
    data.remove('employee_statistics');
  }
  return {'data': data};
}
