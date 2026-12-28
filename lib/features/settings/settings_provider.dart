import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

class AppSettings {
  const AppSettings({
    this.language = AppConstants.defaultLanguage,
    this.fallbackLanguage = AppConstants.fallbackLanguage,
    this.proxyUrl = AppConstants.defaultProxyUrl,
    this.proxyAppKey = '',
    this.tmdbBearerToken = '',
    this.showContinueWatching = true,
  });

  final String language;
  final String fallbackLanguage;
  final String proxyUrl;
  final String proxyAppKey;

  /// Optional BYOK TMDB v4 Bearer token. When non-empty, requests go directly to TMDB.
  final String tmdbBearerToken;
  final bool showContinueWatching;

  bool get usesDirectTmdb => tmdbBearerToken.trim().isNotEmpty;

  AppSettings copyWith({
    String? language,
    String? fallbackLanguage,
    String? proxyUrl,
    String? proxyAppKey,
    String? tmdbBearerToken,
    bool? showContinueWatching,
  }) {
    return AppSettings(
      language: language ?? this.language,
      fallbackLanguage: fallbackLanguage ?? this.fallbackLanguage,
      proxyUrl: proxyUrl ?? this.proxyUrl,
      proxyAppKey: proxyAppKey ?? this.proxyAppKey,
      tmdbBearerToken: tmdbBearerToken ?? this.tmdbBearerToken,
      showContinueWatching: showContinueWatching ?? this.showContinueWatching,
    );
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

class SettingsNotifier extends Notifier<AppSettings> {
  static const _kLanguage = 'settings.language';
  static const _kFallbackLanguage = 'settings.fallbackLanguage';
  static const _kProxyUrl = 'settings.proxyUrl';
  static const _kProxyAppKey = 'settings.proxyAppKey';
  static const _kTmdbToken = 'settings.tmdbBearerToken';
  static const _kShowContinueWatching = 'settings.showContinueWatching';

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedLang = prefs.getString(_kLanguage);
    final deviceLang = AppConstants.resolveDeviceLanguage(
      PlatformDispatcher.instance.locale.languageCode,
    );
    final effectiveLang =
        (savedLang != null && AppConstants.supportedLanguages.containsKey(savedLang))
            ? savedLang
            : deviceLang;

    final savedFallback = prefs.getString(_kFallbackLanguage);
    final effectiveFallback = (savedFallback != null &&
            AppConstants.supportedLanguages.containsKey(savedFallback))
        ? savedFallback
        : AppConstants.fallbackLanguage;

    return AppSettings(
      language: effectiveLang,
      fallbackLanguage: effectiveFallback,
      proxyUrl: prefs.getString(_kProxyUrl) ?? AppConstants.defaultProxyUrl,
      proxyAppKey: prefs.getString(_kProxyAppKey) ?? '',
      tmdbBearerToken: prefs.getString(_kTmdbToken) ?? '',
      showContinueWatching: prefs.getBool(_kShowContinueWatching) ?? true,
    );
  }

  Future<void> setShowContinueWatching(bool value) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setBool(_kShowContinueWatching, value);
    state = state.copyWith(showContinueWatching: value);
  }

  Future<void> setLanguage(String langCode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kLanguage, langCode);
    state = state.copyWith(language: langCode);
  }

  Future<void> setFallbackLanguage(String langCode) async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_kFallbackLanguage, langCode);
    state = state.copyWith(fallbackLanguage: langCode);
  }

  Future<void> setProxyConfig({
    required String proxyUrl,
    required String proxyAppKey,
    required String tmdbBearerToken,
  }) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final cleanProxy = proxyUrl.trim().isEmpty
        ? AppConstants.defaultProxyUrl
        : proxyUrl.trim().replaceAll(RegExp(r'/+$'), '');
    await prefs.setString(_kProxyUrl, cleanProxy);
    await prefs.setString(_kProxyAppKey, proxyAppKey.trim());
    await prefs.setString(_kTmdbToken, tmdbBearerToken.trim());
    state = state.copyWith(
      proxyUrl: cleanProxy,
      proxyAppKey: proxyAppKey.trim(),
      tmdbBearerToken: tmdbBearerToken.trim(),
    );
  }
}

final settingsProvider =
    NotifierProvider<SettingsNotifier, AppSettings>(SettingsNotifier.new);
