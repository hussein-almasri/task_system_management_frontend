import 'package:flutter/foundation.dart';

import '../../../core/errors/app_exception.dart';
import '../data/reports_repository.dart';
import '../models/reports_filters.dart';
import '../models/reports_report.dart';

enum ReportsStatus { loading, loaded, error }

class ReportsState {
  const ReportsState({
    required this.status,
    required this.filters,
    this.report,
    this.errorMessage,
    this.isRefreshing = false,
    this.sessionExpired = false,
  });

  final ReportsStatus status;
  final ReportsFilters filters;
  final ReportsReport? report;
  final String? errorMessage;
  final bool isRefreshing;
  final bool sessionExpired;
}

class ReportsController extends ChangeNotifier {
  ReportsController(this._repository, {required ReportsFilters initialFilters})
    : _initialFilters = initialFilters,
      _state = ReportsState(
        status: ReportsStatus.loading,
        filters: initialFilters,
      );

  final ReportsRepository _repository;
  final ReportsFilters _initialFilters;
  ReportsState _state;
  ReportsState get state => _state;

  bool _isLoading = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> load() async {
    if (_isLoading) {
      return;
    }

    final previous = _state;
    final hasReport = previous.report != null;
    _state = ReportsState(
      status: hasReport ? ReportsStatus.loaded : ReportsStatus.loading,
      filters: previous.filters,
      report: previous.report,
      errorMessage: null,
      isRefreshing: hasReport,
      sessionExpired: previous.sessionExpired,
    );
    await _fetch(previous.filters, previousReport: previous.report);
  }

  Future<void> applyFilters(ReportsFilters filters) async {
    if (_isLoading || _state.filters.sameAs(filters)) {
      return;
    }

    _state = ReportsState(status: ReportsStatus.loading, filters: filters);
    _notifyListeners();
    await _fetch(filters);
  }

  Future<void> resetFilters() => applyFilters(_initialFilters);

  Future<void> _fetch(
    ReportsFilters filters, {
    ReportsReport? previousReport,
  }) async {
    _isLoading = true;
    _notifyListeners();
    try {
      final report = await _repository.getReport(filters);
      _state = ReportsState(
        status: ReportsStatus.loaded,
        filters: filters,
        report: report,
      );
    } on ApiException catch (exception) {
      _setError(exception.message, previousReport, exception.statusCode == 401);
    } on AppException catch (exception) {
      _setError(exception.message, previousReport, false);
    } on FormatException {
      _setError(
        'The reports response could not be read.',
        previousReport,
        false,
      );
    } finally {
      _isLoading = false;
      _notifyListeners();
    }
  }

  void _setError(
    String message,
    ReportsReport? previousReport,
    bool sessionExpired,
  ) {
    _state = ReportsState(
      status: previousReport == null
          ? ReportsStatus.error
          : ReportsStatus.loaded,
      filters: _state.filters,
      report: previousReport,
      errorMessage: message,
      sessionExpired: _state.sessionExpired || sessionExpired,
    );
  }

  void _notifyListeners() {
    if (!_disposed) {
      notifyListeners();
    }
  }
}
