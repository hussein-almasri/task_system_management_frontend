import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';

abstract interface class AdminDashboardRepository {
  Future<int> fetchDepartmentCount();
}

class LaravelAdminDashboardRepository implements AdminDashboardRepository {
  LaravelAdminDashboardRepository(this._apiClient);

  final ApiClient _apiClient;

  @override
  Future<int> fetchDepartmentCount() async {
    final response = await _apiClient.get(ApiEndpoints.departments);
    return parseDepartmentCount(response.data);
  }

  static int parseDepartmentCount(Object? response) {
    if (response is! Map || response['data'] is! List) {
      throw const FormatException(
        'The departments response did not contain a data list.',
      );
    }

    final items = response['data'] as List;
    final metadata = response['meta'];
    final hasPaginationMetadata =
        metadata != null ||
        response.containsKey('links') ||
        response.containsKey('current_page') ||
        response.containsKey('total');
    if (hasPaginationMetadata) {
      final total = metadata is Map ? metadata['total'] : response['total'];
      if (total is! num) {
        throw const FormatException(
          'The paginated departments response did not include a total.',
        );
      }
      return total.toInt();
    }

    for (final item in items) {
      if (item is! Map) {
        throw const FormatException(
          'The departments response contains an invalid item.',
        );
      }
    }
    return items.length;
  }
}
