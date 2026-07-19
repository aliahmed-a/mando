import '../../../core/network/api_client.dart';
import 'models/salesrep_dashboard_summary.dart';

class DashboardApi {
  const DashboardApi(this._client);

  final ApiClient _client;

  Future<SalesRepDashboardSummary> getMySummary() => runApiCall(() async {
        final response = await _client.dio.get('/dashboard/my-summary');
        final envelope = response.data as Map<String, dynamic>;
        return SalesRepDashboardSummary.fromJson(envelope['data'] as Map<String, dynamic>);
      });
}
