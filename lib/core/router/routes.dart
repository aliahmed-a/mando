class Routes {
  Routes._();

  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const notifications = '/notifications';
  static const products = '/products';

  static const startVisit = '/visits/start';
  static const visitDetailPattern = '/visits/:id';
  static const newOrderPattern = '/visits/:id/orders/new';
  static const newPaymentPattern = '/visits/:id/payments/new';
  static const customerDetailPattern = '/customers/:id';
  static const orderDetailPattern = '/orders/:id';
  static const paymentDetailPattern = '/payments/:id';
  static const customerStatementPattern = '/customers/:id/statement';
  static const customerLedgerPattern = '/customers/:id/ledger';
  static const customerCreditProfilePattern = '/customers/:id/credit-profile';
  static const visitHistoryPattern = '/visits/:id/history';
  static const orderHistoryPattern = '/orders/:id/history';
  static const paymentHistoryPattern = '/payments/:id/history';
  static const customerHistoryPattern = '/customers/:id/history';
  static const productHistoryPattern = '/products/:id/history';

  static String visitDetail(String id) => '/visits/$id';
  static String newOrder(String visitId) => '/visits/$visitId/orders/new';
  static String newPayment(String visitId) => '/visits/$visitId/payments/new';
  static String customerDetail(String id) => '/customers/$id';
  static String orderDetail(String id) => '/orders/$id';
  static String paymentDetail(String id) => '/payments/$id';
  static String customerStatement(String id) => '/customers/$id/statement';
  static String customerLedger(String id) => '/customers/$id/ledger';
  static String customerCreditProfile(String id) => '/customers/$id/credit-profile';
  static String visitHistory(String id) => '/visits/$id/history';
  static String orderHistory(String id) => '/orders/$id/history';
  static String paymentHistory(String id) => '/payments/$id/history';
  static String customerHistory(String id) => '/customers/$id/history';
  static String productHistory(String id) => '/products/$id/history';
}
