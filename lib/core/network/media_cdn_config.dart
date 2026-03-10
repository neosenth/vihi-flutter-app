import 'package:flutter_dotenv/flutter_dotenv.dart';

const Set<String> _defaultAllowedMediaCdnHosts = {
  'media.vihi.neosenth.com',
  'media.dev.vihi.neosenth.com',
  'media.staging.vihi.neosenth.com',
};

const String _defaultMediaTokenQueryParam = 'token';
const Set<String> _defaultMediaTokenCookieNames = {'vihi_media_token'};

String _readConfigValue(String key) {
  try {
    final fromDotenv = dotenv.env[key]?.trim();
    if (fromDotenv != null && fromDotenv.isNotEmpty) {
      return fromDotenv;
    }
  } catch (_) {
    // Dotenv may be intentionally unloaded in unit tests.
  }
  return String.fromEnvironment(key, defaultValue: '').trim();
}

Set<String> _parseCsvSet(String raw, {bool lowercase = true}) {
  final out = <String>{};
  for (final token in raw.split(',')) {
    final value = lowercase
        ? token.trim().toLowerCase()
        : token.trim();
    if (value.isNotEmpty) {
      out.add(value);
    }
  }
  return out;
}

Set<String> getAllowedMediaCdnHosts() {
  final configured = _readConfigValue('MEDIA_CDN_ALLOWED_HOSTS');
  if (configured.isEmpty) return _defaultAllowedMediaCdnHosts;
  final parsed = _parseCsvSet(configured);
  return parsed.isEmpty ? _defaultAllowedMediaCdnHosts : parsed;
}

String getMediaTokenQueryParam() {
  final configured = _readConfigValue('MEDIA_TOKEN_QUERY_PARAM').trim();
  if (configured.isEmpty) return _defaultMediaTokenQueryParam;
  return configured;
}

Set<String> getMediaTokenCookieNames() {
  final configured = _readConfigValue('MEDIA_TOKEN_COOKIE_NAMES');
  if (configured.isEmpty) return _defaultMediaTokenCookieNames;
  final parsed = _parseCsvSet(configured, lowercase: false);
  return parsed.isEmpty ? _defaultMediaTokenCookieNames : parsed;
}

String? extractMediaTokenFromSetCookie(String setCookieHeaderValue) {
  for (final cookieName in getMediaTokenCookieNames()) {
    final escaped = RegExp.escape(cookieName);
    final match = RegExp('$escaped=([^;]+)').firstMatch(setCookieHeaderValue);
    final token = match?.group(1);
    if (token != null && token.isNotEmpty) {
      return token;
    }
  }
  return null;
}

bool isAllowedMediaCdnHost(String host) {
  final normalizedHost = host.trim().toLowerCase();
  if (normalizedHost.isEmpty) return false;
  return getAllowedMediaCdnHosts().contains(normalizedHost);
}
