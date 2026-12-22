import 'user.dart';

/// The language the messenger opens in. It speaks Persian and English.
enum Goya24Locale {
  /// Persian.
  fa,

  /// English.
  en,
}

/// The messenger's colours.
enum Goya24Theme {
  /// Light.
  light,

  /// Dark.
  dark,
}

/// Everything the messenger needs to open: the workspace, and who is here.
class Goya24Options {
  /// The workspace, and who is here.
  const Goya24Options({
    required this.workspaceKey,
    this.locale = Goya24Locale.fa,
    this.theme = Goya24Theme.light,
    this.user,
    this.userToken,
    this.origin = defaultOrigin,
  });

  /// Where the messenger is served from. Only for a self-hosted goya24.
  static const defaultOrigin = 'https://goya24.com';

  /// The workspace's public key, from Settings → Install. It looks like
  /// `d24_pk_…` and is safe to ship in the app: it is on every page of the
  /// site too.
  final String workspaceKey;

  /// The language the messenger opens in.
  final Goya24Locale locale;

  /// Light or dark.
  final Goya24Theme theme;

  /// Who is signed in, if anyone. See [Goya24User] for the legacy HMAC
  /// proof. Prefer [userToken] for new integrations.
  final Goya24User? user;

  /// A short-lived HS256 JWT minted on your backend with the workspace
  /// identity secret. This is the recommended identity proof.
  ///
  /// The token travels only in the URL fragment (`#ut=`), never in the
  /// query string: the messenger reads `ut` from `window.location.hash`,
  /// and fragments are not sent to servers or written to HTTP access logs.
  ///
  /// When this is set, it is the identity proof and legacy [user] query
  /// parameters (`uid` / `uhash`) are not sent. An empty string is treated
  /// as absent, so [user] still works.
  ///
  /// Never mint this in the app, and never ship `identity_secret` in the
  /// Flutter binary. Fetch a fresh token from your own authenticated
  /// backend — recommended lifetime one hour, maximum 24 hours.
  final String? userToken;

  /// The origin the messenger is loaded from, without a trailing slash.
  final String origin;

  bool get _hasUserToken => userToken != null && userToken!.isNotEmpty;

  /// The page the WebView loads.
  ///
  /// `/{locale}/widget` with `app=1` — the messenger's own address, in the
  /// mode made for native apps: full screen, open at once, a close button
  /// that asks the app to put it away.
  ///
  /// A [userToken] is passed strictly as `#ut=<encoded jwt>`. Without a
  /// token, a legacy [user] is still passed in the query the way this
  /// package always has, which the messenger still accepts.
  Uri get uri {
    final base =
        origin.endsWith('/') ? origin.substring(0, origin.length - 1) : origin;
    final query = <String, String>{
      'key': workspaceKey,
      'theme': theme.name,
      'app': '1',
      if (!_hasUserToken) ...?user?.toQueryParameters(),
    };
    final page = Uri.parse('$base/${locale.name}/widget')
        .replace(queryParameters: query);
    if (!_hasUserToken) return page;
    return page.replace(
      fragment: 'ut=${Uri.encodeQueryComponent(userToken!)}',
    );
  }

  /// A copy with some fields changed.
  Goya24Options copyWith({
    String? workspaceKey,
    Goya24Locale? locale,
    Goya24Theme? theme,
    Goya24User? user,
    String? userToken,
    String? origin,
  }) =>
      Goya24Options(
        workspaceKey: workspaceKey ?? this.workspaceKey,
        locale: locale ?? this.locale,
        theme: theme ?? this.theme,
        user: user ?? this.user,
        userToken: userToken ?? this.userToken,
        origin: origin ?? this.origin,
      );

  @override
  bool operator ==(Object other) =>
      other is Goya24Options &&
      other.workspaceKey == workspaceKey &&
      other.locale == locale &&
      other.theme == theme &&
      other.user == user &&
      other.userToken == userToken &&
      other.origin == origin;

  @override
  int get hashCode =>
      Object.hash(workspaceKey, locale, theme, user, userToken, origin);
}
