import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/models.dart';

class LocalStore {
  final _prefs = SharedPreferencesAsync();
  String key(String name) => '${ApiConfig.baseUrl}:$name';

  Future<Json?> getSession() async {
    final value = await _prefs.getString(key('session'));
    return value == null ? null : jsonDecode(value) as Json;
  }

  Future<void> saveSession(String token, User user) => _prefs.setString(
    key('session'),
    jsonEncode({'token': token, 'user': user.toJson()}),
  );

  Future<void> clearSession(User user) async {
    await _prefs.remove(key('session'));
    await _prefs.remove(key('lamaran:${user.id}'));
    await _prefs.remove(key('sinkron:${user.id}'));
  }

  Future<bool> getDark() async => await _prefs.getBool('dark') ?? false;
  Future<void> setDark(bool value) => _prefs.setBool('dark', value);

  Future<List<Json>> readList(String name) async {
    final value = await _prefs.getString(key(name));
    return value == null ? [] : (jsonDecode(value) as List).cast<Json>();
  }

  Future<void> saveList(String name, Iterable<Json> data) =>
      _prefs.setString(key(name), jsonEncode(data.toList()));

  Future<String?> getSync(int id) => _prefs.getString(key('sinkron:$id'));
  Future<void> saveSync(int id, DateTime time) =>
      _prefs.setString(key('sinkron:$id'), time.toIso8601String());
}
