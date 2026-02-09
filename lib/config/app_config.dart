/// Global app configuration.
/// API base URL yahan ek jagah set karo — saari services isi ko use karengi.
class AppConfig {
  AppConfig._();

  /// API server base URL
  static const String baseUrl = 'https://payment.inr.brtmultisoftware.com';

  /// API version path (e.g. /api/v1)
  static const String apiPath = '/api/v1';

  /// Full API base URL — use this for all API calls
  /// Example: https://payment.inr.brtmultisoftware.com/api/v1
  static String get apiBaseUrl => '$baseUrl$apiPath';

  // --- Convenience endpoints (optional, for readability)
  static String get authBaseUrl => '$apiBaseUrl/auth';
  static String get adminUpiBaseUrl => '$apiBaseUrl/admin-upi';
  static String get merchantBaseUrl => '$apiBaseUrl/merchant';
  static String get depositRequestsBaseUrl => '$apiBaseUrl/deposit-requests';
  static String get paymentOrdersBaseUrl => '$apiBaseUrl/payment-orders';
  static String get webhookBaseUrl => '$apiBaseUrl/webhook';
}
