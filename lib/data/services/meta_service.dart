import 'package:dio/dio.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/app_config.dart';

/// Instagram API with Instagram Login (no Facebook Page needed).
///
/// FLOW (production):
///  1. Creator taps Connect -> opens instagram.com/oauth/authorize (launchConnect).
///  2. They grant access -> Meta redirects to AppConfig.metaRedirectUri
///     (your Cloud Function) with ?code=...&state=<uid>.
///  3. The Cloud Function exchanges the code for a token USING THE APP SECRET
///     (never in the app), calls fetchInsights(), and writes metrics to
///     users/{uid} (igConnected:true, followers, engagementRate, ...).
///  4. currentUserProvider updates automatically.
///
/// ⚠️ In Development mode only accounts added as **Instagram testers** in the
/// Meta dashboard (Roles) return data. Public creators need App Review + Live.
class MetaService {
  MetaService(this._dio);
  final Dio _dio;

  static const String _graph = 'https://graph.instagram.com';
  static const String _authApi = 'https://api.instagram.com';

  bool get isConfigured =>
      AppConfig.metaAppId.isNotEmpty && AppConfig.metaRedirectUri.isNotEmpty;

  /// Instagram Business Login authorize URL. `state` should be the user's uid.
  /// Uses instagram.com (NOT facebook.com) and the Instagram app id.
  String loginUrl(String state) {
    final params = {
      'client_id': AppConfig.metaAppId, // Instagram app id (e.g. 1031982275942849)
      'redirect_uri': AppConfig.metaRedirectUri,
      'response_type': 'code',
      'scope': AppConfig.metaScopes.join(','),
      'state': state,
    };
    final q = params.entries
        .map((e) => '${e.key}=${Uri.encodeComponent(e.value)}')
        .join('&');
    return 'https://www.instagram.com/oauth/authorize?$q';
  }

  /// Opens the connect flow in the browser / Instagram app.
  /// Returns false if it couldn't be opened or Meta isn't configured yet.
  Future<bool> launchConnect(String uid) async {
    if (!isConfigured) return false;
    final uri = Uri.parse(loginUrl(uid));
    if (!await canLaunchUrl(uri)) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// (Server-side) exchange the OAuth code for a short-lived token.
  /// Needs the app SECRET, so normally this runs in your Cloud Function.
  Future<Map<String, dynamic>> exchangeCode({
    required String code,
    required String appSecret,
  }) async {
    final res = await _dio.post(
      '$_authApi/oauth/access_token',
      data: FormData.fromMap({
        'client_id': AppConfig.metaAppId,
        'client_secret': appSecret,
        'grant_type': 'authorization_code',
        'redirect_uri': AppConfig.metaRedirectUri,
        'code': code,
      }),
    );
    return Map<String, dynamic>.from(res.data); // {access_token, user_id, permissions}
  }

  /// (Server-side) convert short-lived -> long-lived (~60 days) token.
  Future<String> longLivedToken({
    required String shortToken,
    required String appSecret,
  }) async {
    final res = await _dio.get('$_graph/access_token', queryParameters: {
      'grant_type': 'ig_exchange_token',
      'client_secret': appSecret,
      'access_token': shortToken,
    });
    return res.data['access_token'] as String;
  }

  /// REAL Instagram Graph insights for the authenticated account.
  /// Given a valid access token, returns a metrics map ready to store on the
  /// user. Works with a token you generate in the dashboard for a tester.
  Future<Map<String, dynamic>> fetchInsights({required String accessToken}) async {
    // Profile basics
    final me = await _dio.get('$_graph/me', queryParameters: {
      'fields': 'user_id,username,account_type,followers_count,media_count',
      'access_token': accessToken,
    });
    final username = me.data['username'] ?? '';
    final followers = (me.data['followers_count'] ?? 0) as int;
    final mediaCount = (me.data['media_count'] ?? 0) as int;

    // Recent media -> estimate avg likes / comments / reach + engagement
    final media = await _dio.get('$_graph/me/media', queryParameters: {
      'fields': 'like_count,comments_count',
      'limit': 12,
      'access_token': accessToken,
    });
    final items = (media.data['data'] as List?) ?? [];
    int likes = 0, comments = 0;
    for (final m in items) {
      likes += (m['like_count'] ?? 0) as int;
      comments += (m['comments_count'] ?? 0) as int;
    }
    final n = items.isEmpty ? 1 : items.length;
    final avgLikes = likes ~/ n;
    final avgComments = comments ~/ n;
    final engagement =
        followers == 0 ? 0.0 : (((likes + comments) / n) / followers) * 100;

    // Account-level reach (last 30 days) — best-effort; ignore if unavailable.
    int reach = 0;
    try {
      final igId = me.data['user_id'];
      final ins = await _dio.get('$_graph/$igId/insights', queryParameters: {
        'metric': 'reach',
        'period': 'days_28',
        'access_token': accessToken,
      });
      final v = (ins.data['data'] as List?)?.first?['values']?.first?['value'];
      if (v is int) reach = v;
    } catch (_) {/* reach not available for this account/permission */}

    return {
      'igUserId': username,
      'igConnected': true,
      'followers': followers,
      'mediaCount': mediaCount,
      'avgLikes': avgLikes,
      'avgReach': reach,
      'engagementRate': double.parse(engagement.toStringAsFixed(2)),
      'igSyncedAt': DateTime.now(),
      'igAvgComments': avgComments,
    };
  }

  /// (Server-side / tester) send a DM in reply to a comment — the core of
  /// Auto-DM. In production your webhook Cloud Function calls this when a
  /// comment matches a keyword.
  Future<void> sendCommentReplyDm({
    required String igUserId,
    required String commentId,
    required String message,
    required String accessToken,
  }) async {
    await _dio.post(
      '$_graph/$igUserId/messages',
      queryParameters: {'access_token': accessToken},
      data: {
        'recipient': {'comment_id': commentId},
        'message': {'text': message},
      },
    );
  }
}