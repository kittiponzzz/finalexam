import 'package:shared_preferences/shared_preferences.dart';

abstract class LocalStorage {
  Future<bool> setString(String key, String value);
  Future<bool> setBool(String key, bool value);
  Future<bool> setInt(String key, int value);
  Future<bool> setDouble(String key, double value);
  Future<bool> setStringList(String key, List<String> value);

  Future<String?> getString(String key);
  Future<bool?> getBool(String key);
  Future<int?> getInt(String key);
  Future<double?> getDouble(String key);
  Future<List<String>?> getStringList(String key);

  Future<bool> remove(String key);
  Future<bool> clear();
}

class LocalStorageImpl implements LocalStorage {
  final SharedPreferences _prefs;

  LocalStorageImpl(this._prefs);

  @override
  Future<bool> setBool(String key, bool value) async {
    return await _prefs.setBool(key, value);
  }

  @override
  Future<bool> setDouble(String key, double value) async {
    return await _prefs.setDouble(key, value);
  }

  @override
  Future<bool> setInt(String key, int value) async {
    return await _prefs.setInt(key, value);
  }

  @override
  Future<bool> setString(String key, String value) async {
    return await _prefs.setString(key, value);
  }

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    return await _prefs.setStringList(key, value);
  }

  @override
  Future<bool> clear() async {
    return await _prefs.clear();
  }

  @override
  Future<bool> remove(String key) async {
    return await _prefs.remove(key);
  }

  @override
  Future<bool?> getBool(String key) {
    return Future.value(_prefs.getBool(key));
  }

  @override
  Future<double?> getDouble(String key) {
    return Future.value(_prefs.getDouble(key));
  }

  @override
  Future<int?> getInt(String key) {
    return Future.value(_prefs.getInt(key));
  }

  @override
  Future<String?> getString(String key) {
    return Future.value(_prefs.getString(key));
  }

  @override
  Future<List<String>?> getStringList(String key) {
    return Future.value(_prefs.getStringList(key));
  }
}
