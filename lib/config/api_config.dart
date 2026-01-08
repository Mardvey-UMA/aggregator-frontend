class ApiConfig {
  // Base URLs - Update these to your actual backend URLs
  static const String authBaseUrl = 'http://localhost:8080/api/v1';
  static const String contentBaseUrl = 'http://localhost:8081/api/v1';

  // Timeouts
  static const Duration connectTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
  static const Duration sendTimeout = Duration(seconds: 30);

  // Authentication endpoints (Auth Service)
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String logoutEndpoint = '/auth/logout';
  static const String meEndpoint = '/auth/me';

  // Onboarding endpoints (Auth Service)
  static const String onboardingStatusEndpoint = '/onboarding/status';
  static const String onboardingCategoriesEndpoint = '/onboarding/categories';
  static const String onboardingContentTypesEndpoint = '/onboarding/content-types';
  static const String onboardingCompleteEndpoint = '/onboarding/complete';
  static const String onboardingSkipEndpoint = '/onboarding/skip';

  // Content endpoints (Content Service)
  static const String feedEndpoint = '/content/feed';
  static const String trendingEndpoint = '/content/trending';
  static const String searchEndpoint = '/content/search';
  static const String contentEndpoint = '/content';
  static const String bookmarksEndpoint = '/content/bookmarks';

  // Headers
  static const String authorizationHeader = 'Authorization';
  static const String bearerPrefix = 'Bearer';
  static const String contentTypeHeader = 'Content-Type';
  static const String applicationJson = 'application/json';
  static const String sessionIdHeader = 'X-Session-Id';

  // Token keys for secure storage
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String tokenExpiryKey = 'token_expiry';
  static const String userIdKey = 'user_id';
  static const String sessionIdKey = 'session_id';

  // Pagination defaults
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;

  // Token expiration buffer (refresh token before it expires)
  static const Duration tokenExpirationBuffer = Duration(minutes: 2);
}
