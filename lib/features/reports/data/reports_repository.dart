import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/reports_filters.dart';
import '../models/reports_report.dart';

abstract interface class ReportsRepository {
  Future<ReportsReport> getReport(ReportsFilters filters);
}

class LaravelReportsRepository implements ReportsRepository {
  LaravelReportsRepository(this._api);

  final ApiRequester _api;

  @override
  Future<ReportsReport> getReport(ReportsFilters filters) async {
    final path = Uri(
      path: ApiEndpoints.reports,
      queryParameters: filters.toQueryParameters(),
    ).toString();
    final response = await _api.get(path);
    return ReportsReport.fromResponse(response.data);
  }
}
