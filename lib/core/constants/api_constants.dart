// ApiConstants — single source of truth for every network endpoint.
//
// WHY centralise URLs here:
//  • Swapping base URL (dev → staging → prod) is a one-line change.
//  • Typos in endpoint strings are caught at compile time via constants.
//  • Feature datasources never hardcode strings — they import from here,
//    making global renames trivial.

class ApiConstants {
  ApiConstants._(); // Utility class — not meant to be instantiated.

  // ── Base URLs ──────────────────────────────────────────────────────────────
  // dummyjson.com is our free mock REST API for development.
  // Swap baseUrl to baseUrlProd when real backend is ready.
  static const String baseUrlDev  = 'https://dummyjson.com';
  static const String baseUrlProd = 'https://api.yourshop.com'; // TODO: set real prod URL

  // Drive via --dart-define=ENV=prod to toggle without code change:
  // flutter run --dart-define=ENV=prod
  static const String baseUrl = String.fromEnvironment('BASE_URL', defaultValue: baseUrlDev);

  // ── Timeouts (milliseconds) ────────────────────────────────────────────────
  static const int connectTimeoutMs = 30000;
  static const int receiveTimeoutMs = 30000;
  static const int sendTimeoutMs    = 30000;

  // ── Auth endpoints ─────────────────────────────────────────────────────────
  static const String login        = '/auth/login';
  static const String logout       = '/auth/logout';
  static const String refreshToken = '/auth/refresh';
  static const String register     = '/auth/register';
  static const String me           = '/auth/me';

  // ── Product endpoints ──────────────────────────────────────────────────────
  static const String products           = '/products';
  static const String productDetail      = '/products/{id}';
  static const String productSearch      = '/products/search';
  static const String productsByCategory = '/products/category/{category}';
  static const String categories         = '/products/categories';

  // ── Cart endpoints ─────────────────────────────────────────────────────────
  static const String carts     = '/carts';
  static const String cartById  = '/carts/{id}';
  static const String userCarts = '/carts/user/{userId}';
  static const String addToCart = '/carts/add';

  // ── Order endpoints ────────────────────────────────────────────────────────
  static const String orders      = '/orders';
  static const String orderDetail = '/orders/{id}';
  static const String placeOrder  = '/orders/place';

  // ── User endpoints ─────────────────────────────────────────────────────────
  static const String users         = '/users';
  static const String userById      = '/users/{id}';
  static const String updateUser    = '/users/{id}';

  // ── Header keys ───────────────────────────────────────────────────────────
  static const String authHeader      = 'Authorization';
  static const String contentTypeJson = 'application/json';
  static const String acceptJson      = 'application/json';

  // ── Common query-param keys ────────────────────────────────────────────────
  static const String limitParam  = 'limit';
  static const String skipParam   = 'skip';
  static const String searchParam = 'q';
  static const String sortByParam = 'sortBy';
  static const String orderParam  = 'order';

  // ── Path builder ──────────────────────────────────────────────────────────
  // Usage: ApiConstants.buildPath(ApiConstants.productDetail, {'id': '42'})
  static String buildPath(String template, Map<String, String> params) {
    var path = template;
    for (final entry in params.entries) {
      path = path.replaceAll('{${entry.key}}', entry.value);
    }
    return path;
  }
}
