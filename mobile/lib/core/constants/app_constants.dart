class AppConstants {
  // API Configuration
  static const String baseUrl = 'https://api.sama-audio.social';
  static const String wsUrl = 'https://ws.sama-audio.social';
  static const String apiVersion = 'v1';

  // Auth Configuration
  static const int accessTokenTTL = 15; // minutes
  static const int refreshTokenTTL = 7; // days
  static const int otpRequestCooldown = 60; // seconds
  static const int maxOtpRequestsPerMin = 5;
  static const int maxFailedOtpAttempts = 3;
  static const int otpLockoutDuration = 15; // minutes

  // Call Configuration
  static const int callReconnectMaxRetries = 3;
  static const List<int> callReconnectDelays = [1, 2, 4]; // seconds
  static const int callTimerSyncInterval = 10; // seconds
  static const int minBalanceForCall = 60; // seconds (1 minute in seconds)
  static const double platformCommission = 0.20; // 20%

  // Wallet Configuration
  static const double cashbackThreshold = 500.0; // rupees
  static const double cashbackPercentage = 0.10; // 10%
  static const String currencySymbol = '₹';

  // Review Configuration
  static const int maxReviewLength = 200;
  static const int minReviewLength = 10;
  static const int recentReviewsWeight = 3; // weight for reviews in last 7 days

  // Match History
  static const int maxMatchHistory = 50;

  // Pagination
  static const int defaultPageSize = 20;

  // WebRTC Configuration
  static const String webrtcPolicy = 'max-compat';
  static const String stunServer = 'stun:stun.l.google.com:19302';

  // Storage Keys
  static const String accessTokenKey = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userIdKey = 'user_id';
  static const String deviceIdKey = 'device_id';
  static const String lastActiveKey = 'last_active';

  // Notification Types
  static const String notifMissedCall = 'missed_call';
  static const String notifRechargeSuccess = 'recharge_success';
  static const String notifReviewReceived = 'review_received';
  static const String notifExpertAvailable = 'expert_available';

  // Expert Categories
  static const List<String> expertCategories = [
    'Career Coaching',
    'Life Coaching',
    'Relationship Advice',
    'Mental Health',
    'Finance Consulting',
    'Tech Mentorship',
    'Language Learning',
    'Fitness Coaching',
    'Spiritual Guidance',
    'Legal Advice',
  ];

  // Languages
  static const List<String> supportedLanguages = [
    'English',
    'Hindi',
    'Spanish',
    'French',
    'German',
    'Chinese',
    'Japanese',
    'Korean',
    'Portuguese',
    'Arabic',
  ];
}