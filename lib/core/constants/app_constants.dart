// AppConstants — non-network app-wide constants.

class AppConstants {
  AppConstants._();

  static const String appName    = 'ShopEase';
  static const String appVersion = '1.0.0';

  // ── SharedPreferences keys ─────────────────────────────────────────────────
  // WHY constants for SP keys: prevents key-name drift between write and read sites.
  static const String tokenKey        = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey       = 'user_id';
  static const String cartCacheKey    = 'local_cart_cache';

  // ── Pagination ─────────────────────────────────────────────────────────────
  static const int defaultPageLimit = 20;
  static const int defaultSkip      = 0;

  // ── UI ─────────────────────────────────────────────────────────────────────
  static const double cardBorderRadius  = 12.0;
  static const double screenPadding     = 16.0;
  static const double sectionSpacing    = 24.0;
}
