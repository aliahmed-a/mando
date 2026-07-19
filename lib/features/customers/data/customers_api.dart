import '../../../core/network/api_client.dart';
import '../../../core/network/paged_result.dart';
import 'models/customer.dart';
import 'models/customer_action_history.dart';
import 'models/customer_balance.dart';
import 'models/customer_credit_profile.dart';
import 'models/customer_financial_ledger.dart';
import 'models/customer_statement.dart';

class CustomersApi {
  const CustomersApi(this._client);

  final ApiClient _client;

  Future<PagedResult<Customer>> getCustomers({String? search, int pageNumber = 1, int pageSize = 50}) =>
      runApiCall(() async {
        final response = await _client.dio.get(
          '/customers',
          queryParameters: {
            'pageNumber': pageNumber,
            'pageSize': pageSize,
            if (search != null && search.isNotEmpty) 'search': search,
          },
        );
        final envelope = response.data as Map<String, dynamic>;
        return PagedResult.fromJson(envelope['data'] as Map<String, dynamic>, Customer.fromJson);
      });

  Future<CustomerBalance> getBalance(String customerId) => runApiCall(() async {
        final response = await _client.dio.get('/customers/$customerId/balance');
        final envelope = response.data as Map<String, dynamic>;
        return CustomerBalance.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<CustomerStatement> getStatement(String customerId) => runApiCall(() async {
        final response = await _client.dio.get('/customers/$customerId/statement');
        final envelope = response.data as Map<String, dynamic>;
        return CustomerStatement.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<CustomerFinancialLedger> getFinancialLedger(String customerId) => runApiCall(() async {
        final response = await _client.dio.get('/customers/$customerId/financial-ledger');
        final envelope = response.data as Map<String, dynamic>;
        return CustomerFinancialLedger.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<CustomerCreditProfile> getCreditProfile(String customerId) => runApiCall(() async {
        final response = await _client.dio.get('/customers/$customerId/credit-profile');
        final envelope = response.data as Map<String, dynamic>;
        return CustomerCreditProfile.fromJson(envelope['data'] as Map<String, dynamic>);
      });

  Future<List<CustomerActionHistoryEntry>> getHistory(String customerId) => runApiCall(() async {
        final response = await _client.dio.get('/customers/$customerId/history');
        final envelope = response.data as Map<String, dynamic>;
        return (envelope['data'] as List)
            .map((e) => CustomerActionHistoryEntry.fromJson(e as Map<String, dynamic>))
            .toList();
      });
}
