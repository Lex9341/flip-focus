import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class SessionLocalStorage {
  static const timerKey = 'timer_sessions_v1';
  static const focusKey = 'focus_sessions_v1';
  static const checkpointKey = 'running_checkpoint_v1';

  Future<List<Map<String, dynamic>>> read(String key) async {
    final SharedPreferences preferences;
    try {
      preferences = await SharedPreferences.getInstance();
    } on Object {
      return const [];
    }

    final List<String> values;
    try {
      values = preferences.getStringList(key) ?? const [];
    } on Object {
      return const [];
    }

    final entries = <Map<String, dynamic>>[];
    for (final value in values) {
      try {
        final decoded = jsonDecode(value);
        if (decoded is Map<String, dynamic>) entries.add(decoded);
      } on Object {
        // Ignore corrupted entries and keep loading the rest of history.
      }
    }
    return entries;
  }

  Future<void> append(String key, Map<String, dynamic> value) async {
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(key) ?? <String>[];
    await preferences.setStringList(key, [jsonEncode(value), ...values]);
  }

  Future<void> remove(String key, String id) async {
    final preferences = await SharedPreferences.getInstance();
    final values = preferences.getStringList(key) ?? <String>[];
    final filtered = values.where((value) {
      try {
        final decoded = jsonDecode(value);
        return !(decoded is Map<String, dynamic> && decoded['id'] == id);
      } on Object {
        return true;
      }
    }).toList();
    await preferences.setStringList(key, filtered);
  }

  Future<void> clear(String key) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(key);
  }

  Future<void> writeObject(String key, Map<String, dynamic> value) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, jsonEncode(value));
  }

  Future<Map<String, dynamic>?> readObject(String key) async {
    final SharedPreferences preferences;
    try {
      preferences = await SharedPreferences.getInstance();
    } on Object {
      return null;
    }
    final raw = preferences.getString(key);
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on Object {
      return null;
    }
  }

  Future<void> removeObject(String key) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(key);
  }
}
