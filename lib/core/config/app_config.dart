/// Central app configuration.
///
/// 🔑 PLUG YOUR KEYS HERE. Nothing else hardcodes secrets.
/// For production, prefer --dart-define or a Cloud Function so the MSG91
/// authkey is never shipped inside the client binary (see functions/index.js).
class AppConfig {
  AppConfig._();

  static const String appName = 'Influencer Connect';

  // ---- MSG91 (OTP) ----
  // You said you have these. Paste them or pass via --dart-define.
  static const String msg91AuthKey = String.fromEnvironment('MSG91_AUTHKEY',
      defaultValue: '404117AQvUYpgj64e33a96P1');
  static const String msg91TemplateId = String.fromEnvironment(
      'MSG91_TEMPLATE_ID',
      defaultValue: '64e3441ad6fc05126946fb23');
  static const String msg91SenderId =
      String.fromEnvironment('MSG91_SENDER_ID', defaultValue: 'VATSCR');

  /// If true, the app calls a Cloud Function (recommended, keeps authkey secret).
  /// If false, it calls MSG91 REST directly from the client (fine for dev/testing).
  static const bool useCloudFunctionsForOtp = false;

  /// Your deployed Cloud Functions base URL (only used when the flag above is true).
  static const String functionsBaseUrl =
      String.fromEnvironment('FUNCTIONS_BASE_URL', defaultValue: '');

  // ---- Razorpay (inPass) ----
  // Get your Key ID from Razorpay Dashboard (https://dashboard.razorpay.com)
  // Pass via: flutter run --dart-define=RAZORPAY_KEY_ID=your_key_id
  static const String razorpayKeyId = String.fromEnvironment('RAZORPAY_KEY_ID',
      defaultValue: 'rzp_test_SytU0WbPqoBdi0');

  // ---- OpenAI (AI Studio features) ----
  // Get your key: https://platform.openai.com/api-keys
  // Pass via: flutter run --dart-define=OPENAI_API_KEY=sk-...
  // OR paste directly as defaultValue below (dev only — never ship key in prod binary).
 static const String openAiApiKey = String.fromEnvironment(
  'OPENAI_API_KEY',
  defaultValue: '',
);
  // ---- Instagram (Meta) API — Instagram Business Login ----
  // ⚠️ Live insights + Auto-DM need Meta App Review + Live mode. In Development
  // mode ONLY accounts added as Instagram testers (Roles tab) return data.

  /// The INSTAGRAM app id (Instagram → API setup → "Instagram app ID"),
  /// NOT the top-level App ID (1565...).
  static const String metaAppId =
      String.fromEnvironment('META_APP_ID', defaultValue: '1031982275942849');

  /// Not used for Instagram Business Login (that's a Facebook-Login concept).
  /// Kept only so older references don't break.
  static const String metaConfigId = String.fromEnvironment('META_CONFIG_ID',
      defaultValue: '1426179195974263');

  /// Instagram Business Login redirect. Point this at your Cloud Function that
  /// exchanges the code (using the app SECRET, server-side) + fetches insights
  /// + writes them to users/{uid}.
  /// MUST also be added under: Instagram → API setup with Instagram business
  /// login → OAuth redirect URIs (exactly the same string).
  static const String metaRedirectUri = String.fromEnvironment(
      'META_REDIRECT_URI',
      defaultValue:
          'https://us-central1-influencer-connecto.cloudfunctions.net/metaCallback');

  static const String graphVersion = 'v21.0';

  /// Instagram-Login scope names (these are DIFFERENT from the old Facebook-Login
  /// scopes like 'instagram_basic'). Using the wrong names => "invalid scope".
  static const List<String> metaScopes = [
    'instagram_business_basic',
    'instagram_business_manage_insights',
    'instagram_business_manage_messages',
    'instagram_business_manage_comments',
    'instagram_business_content_publish',
  ];

  /// Only these numbers can log in as ANY role and access the Admin panel.
  /// Stored as 12-digit msisdn (91 + 10 digits).
  static const List<String> adminPhones = ['919801888417'];

  static const String supportPhone = '+919801888417';
  static const String supportEmail = 'support@influencerconnect.app';
}