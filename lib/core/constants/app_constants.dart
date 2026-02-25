class AppConstants {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.cricketai.example.com',
  );
  
  // Subscription Pricing & Entitlements
  static const String premiumEntitlementId = 'premium';
  static const String playerTierPrice = '£7.99';
  static const String coachTierPrice = '£39.99';
  static const String academyTierPrice = '£99';

  // Feature Keys for Gating
  static const String feat3DTrajectory = '3d_trajectory';
  static const String featSwingSeam = 'swing_seam';
  static const String featUnlimitedDeliveries = 'unlimited_deliveries';
}
