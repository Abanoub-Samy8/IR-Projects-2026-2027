import 'package:shared_preferences/shared_preferences.dart';

import 'search_mode.dart';

/// Persists the user's backend URL and preferred search mode across restarts.
class SettingsStore {
  // ignore: prefer_initializing_formals
  SettingsStore({SharedPreferences? preferences}) : _preferences = preferences;

  static const _baseUrlKey = 'api.base_url';
  static const _searchModeKey = 'ask.search_mode';

  SharedPreferences? _preferences;

  Future<SharedPreferences> get _instance async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  Future<String?> readBaseUrl() async {
    final preferences = await _instance;
    return preferences.getString(_baseUrlKey);
  }

  Future<void> saveBaseUrl(String url) async {
    final preferences = await _instance;
    await preferences.setString(_baseUrlKey, url);
  }

  Future<SearchMode?> readSearchMode() async {
    final preferences = await _instance;
    final code = preferences.getString(_searchModeKey);
    if (code == null) return null;
    return SearchModeX.fromCode(code);
  }

  Future<void> saveSearchMode(SearchMode mode) async {
    final preferences = await _instance;
    await preferences.setString(_searchModeKey, mode.apiValue);
  }
}
