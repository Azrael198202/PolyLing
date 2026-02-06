class FeatureFlags {
  static const int freeTargetLimit = 4;
  static const int paidTargetLimit = 6;
  static const bool enablePaidTier = false;
}

class ApiConfig {
  static const String googleApiKey =
      String.fromEnvironment('GOOGLE_TRANSLATE_API_KEY');
}
