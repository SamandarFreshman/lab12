import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._prefs);
  final SharedPreferences _prefs;
  static const _dark = 'dark_mode', _size = 'page_size', _nats = 'nationalities', _seed = 'seed';
  bool get darkMode => _prefs.getBool(_dark) ?? false;
  int get pageSize => _prefs.getInt(_size) ?? 20;
  List<String> get nationalities => List.unmodifiable(_prefs.getStringList(_nats) ?? []);
  Future<void> _write(Future<bool> operation) async {
    if (!await operation) { throw StateError('Could not save settings. Please try again.'); }
  }
  Future<void> setDarkMode(bool value) => _write(_prefs.setBool(_dark, value));
  Future<void> setPageSize(int value) {
    if (![10, 20, 50].contains(value)) { throw ArgumentError.value(value, 'pageSize'); }
    return _write(_prefs.setInt(_size, value));
  }
  Future<void> setNationalities(List<String> value) => _write(_prefs.setStringList(_nats, value));
  Future<void> setSeed(String value) => _write(_prefs.setString(_seed, value));
  Future<String> getSeed() async {
    final saved = _prefs.getString(_seed);
    if (saved != null) return saved;
    final seed = DateTime.now().microsecondsSinceEpoch.toString();
    await setSeed(seed);
    return seed;
  }
  Future<void> reset() async {
    for (final key in [_dark, _size, _nats, _seed]) { await _write(_prefs.remove(key)); }
  }
}
