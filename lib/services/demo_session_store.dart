import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Browser-backed on Flutter Web and platform-backed on mobile/desktop.
class DemoSessionStore {
  DemoSessionStore._();
  static const _usersKey = 'mehnatse_demo_users_v1';
  static const _sessionKey = 'mehnatse_demo_session_v1';
  static const _rememberMeKey = 'mehnatse_demo_remember_me_v1';
  static const _rememberedIdentifierKey = 'mehnatse_demo_remembered_identifier_v1';

  static Future<bool> rememberMeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_rememberMeKey) ?? false;
  }

  static Future<String?> rememberedIdentifier() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_rememberedIdentifierKey);
  }

  static Future<void> saveRememberMe({
    required bool enabled,
    required String identifier,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_rememberMeKey, enabled);
    if (enabled) {
      await prefs.setString(_rememberedIdentifierKey, identifier.trim());
    } else {
      await prefs.remove(_rememberedIdentifierKey);
    }
  }

  /// Local-only password reset. Identity is checked using the registered
  /// email/mobile pair; no email or API request is sent in demo mode.
  static Future<bool> resetPassword({
    required String identifier,
    required String mobile,
    required String newPassword,
  }) async {
    final value = identifier.trim().toLowerCase();
    final phone = mobile.trim();
    final users = await _users();
    final index = users.indexWhere((user) =>
        (user['email'] ?? '').toString().toLowerCase() == value &&
        (user['mobile'] ?? '').toString() == phone);
    final prefs = await SharedPreferences.getInstance();

    if (index >= 0) {
      users[index]['password'] = newPassword;
      await prefs.setString(_usersKey, jsonEncode(users));
      return true;
    }

    final rawProfile = prefs.getString('mehnatse_demo_profile_900000');
    final profile = rawProfile == null
        ? <String, dynamic>{
            'id': 900000,
            'name': 'Demo Student',
            'email': 'demo@mehnatse.com',
            'mobile': '9999999999',
            'user_type': 'student',
          }
        : Map<String, dynamic>.from(jsonDecode(rawProfile));
    if (value == (profile['email'] ?? '').toString().toLowerCase() &&
        phone == (profile['mobile'] ?? '').toString()) {
      profile['password'] = newPassword;
      await prefs.setString('mehnatse_demo_profile_900000', jsonEncode(profile));
      return true;
    }
    return false;
  }
  static Future<String> _enrollmentsKey() async {
    final user = await session();
    final userId = user?['id']?.toString() ?? 'guest';
    return 'mehnatse_demo_enrollments_v1_user_$userId';
  }

  static Future<List<Map<String, dynamic>>> _users() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return <Map<String, dynamic>>[];
    try {
      return (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static Future<Map<String, dynamic>?> register({
    required String name,
    required String email,
    required String mobile,
    required String password,
  }) async {
    final users = await _users();
    final normalized = email.trim().toLowerCase();
    if (users.any((u) => (u['email'] ?? '').toString().toLowerCase() == normalized)) {
      return null;
    }
    final user = <String, dynamic>{
      'id': 900001 + users.length,
      'name': name.trim(),
      'email': normalized,
      'mobile': mobile.trim(),
      'password': password,
      'user_type': 'student',
    };
    users.add(user);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    await _saveSession(user);
    return user;
  }

  static Future<Map<String, dynamic>?> login({
    required String identifier,
    required String password,
  }) async {
    final users = await _users();
    final value = identifier.trim().toLowerCase();
    final matches = users.where((u) =>
      ((u['email'] ?? '').toString().toLowerCase() == value ||
       (u['mobile'] ?? '').toString() == identifier.trim()) &&
      (u['password'] ?? '').toString() == password);
    if (matches.isNotEmpty) {
      await _saveSession(matches.first);
      return matches.first;
    }
    // Convenient local-only demo credentials. Not accepted by API mode.
    final prefs = await SharedPreferences.getInstance();
    final savedProfile = prefs.getString('mehnatse_demo_profile_900000');
    final savedUser = savedProfile == null
        ? null
        : Map<String, dynamic>.from(jsonDecode(savedProfile));
    final savedEmail = savedUser?['email']?.toString().toLowerCase();
    if ((value == 'demo@mehnatse.com' || value == 'demo' ||
         (savedEmail != null && value == savedEmail)) &&
        password == ((savedUser?['password'] ?? 'demo123').toString())) {
      final user = savedProfile == null
          ? <String, dynamic>{
              'id': 900000,
              'name': 'Demo Student',
              'email': 'demo@mehnatse.com',
              'mobile': '9999999999',
              'user_type': 'student',
            }
          : Map<String, dynamic>.from(jsonDecode(savedProfile));
      await _saveSession(user);
      return user;
    }
    return null;
  }

  static Future<void> _saveSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> session() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null) return null;
    try { return Map<String, dynamic>.from(jsonDecode(raw)); } catch (_) { return null; }
  }


  static Future<Map<String, dynamic>?> updateProfile({
    required String name,
    required String email,
    required String mobile,
  }) async {
    final current = await session();
    if (current == null) return null;
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || name.trim().isEmpty) return null;

    final users = await _users();
    final currentId = current['id']?.toString();
    final duplicate = users.any((u) =>
        u['id']?.toString() != currentId &&
        (u['email'] ?? '').toString().toLowerCase() == normalizedEmail);
    if (duplicate) return null;

    current['name'] = name.trim();
    current['email'] = normalizedEmail;
    current['mobile'] = mobile.trim();
    for (var i = 0; i < users.length; i++) {
      if (users[i]['id']?.toString() == currentId) {
        users[i] = {...users[i], ...current};
      }
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    if (currentId == '900000') {
      await prefs.setString('mehnatse_demo_profile_900000', jsonEncode(current));
    }
    await _saveSession(current);
    return current;
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }

  static Future<List<int>> enrolledIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(await _enrollmentsKey());
    if (raw == null) return <int>[];
    try { return (jsonDecode(raw) as List).map((e) => int.parse(e.toString())).toList(); } catch (_) { return <int>[]; }
  }

  static Future<String> _lectureProgressKey(int lectureId) async {
    final user = await session();
    final userId = user?['id']?.toString() ?? 'guest';
    return 'mehnatse_demo_progress_v1_user_${userId}_lecture_${lectureId}';
  }

  static Future<int> lectureProgress(int lectureId) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(await _lectureProgressKey(lectureId)) ?? 0;
  }

  static Future<void> saveLectureProgress(int lectureId, int seconds) async {
    if (lectureId <= 0 || seconds < 0) return;
    final prefs = await SharedPreferences.getInstance();
    final key = await _lectureProgressKey(lectureId);
    final previous = prefs.getInt(key) ?? 0;
    if (seconds > previous) await prefs.setInt(key, seconds);
  }

  static Future<String> _testAttemptsKey() async {
    final user = await session();
    final userId = user?['id']?.toString() ?? 'guest';
    return 'mehnatse_demo_test_attempts_v1_user_$userId';
  }

  static Future<List<Map<String, dynamic>>> testAttempts({int? courseId}) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(await _testAttemptsKey());
    if (raw == null) return <Map<String, dynamic>>[];
    try {
      final attempts = (jsonDecode(raw) as List)
          .whereType<Map>()
          .map((item) => Map<String, dynamic>.from(item))
          .toList()
          .reversed
          .toList();
      if (courseId == null) return attempts;
      return attempts.where((attempt) =>
          int.tryParse(attempt['courseId']?.toString() ?? '') == courseId).toList();
    } catch (_) {
      return <Map<String, dynamic>>[];
    }
  }

  static Future<void> saveTestAttempt(Map<String, dynamic> attempt) async {
    final prefs = await SharedPreferences.getInstance();
    final key = await _testAttemptsKey();
    final raw = prefs.getString(key);
    final attempts = raw == null
        ? <Map<String, dynamic>>[]
        : (jsonDecode(raw) as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
    attempts.add(attempt);
    await prefs.setString(key, jsonEncode(attempts));
  }

  static Future<void> enroll(Iterable<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final all = (await enrolledIds()).toSet()..addAll(ids);
    await prefs.setString(await _enrollmentsKey(), jsonEncode(all.toList()));
  }
}
