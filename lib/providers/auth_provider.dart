import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_response.dart';
import '../models/user_model.dart';
import '../services/api_client.dart';

class AuthProvider extends ChangeNotifier {
  final ApiClient api;

  AuthProvider(this.api);

  String? token;
  UserModel? user;
  bool loading = true;
  bool busy = false;
  String? busyMessage;

  Future<void> bootstrap() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token');
    final id = prefs.getInt('userId');
    final name = prefs.getString('name');
    final phone = prefs.getString('phone');
    if (token != null && id != null && name != null && phone != null) {
      api.setToken(token);
      user = UserModel(id: id, name: name, phone: phone);
    }
    loading = false;
    notifyListeners();
  }

  Future<void> register(String name, String phone, String password) async {
    await _withBusy('Creating account…', () async {
      final data = await api.post('/api/auth/register', {
        'name': name,
        'phone': phone,
        'password': password,
      });
      await _save(AuthResponse.fromJson(Map<String, dynamic>.from(data as Map)));
    });
  }

  Future<void> login(String phone, String password) async {
    await _withBusy('Signing in…', () async {
      final data = await api.post('/api/auth/login', {
        'phone': phone,
        'password': password,
      });
      await _save(AuthResponse.fromJson(Map<String, dynamic>.from(data as Map)));
    });
  }

  Future<void> logout() async {
    await _withBusy('Signing out…', () async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
      token = null;
      user = null;
      api.setToken(null);
    });
  }

  Future<void> _withBusy(String message, Future<void> Function() action) async {
    busy = true;
    busyMessage = message;
    notifyListeners();
    try {
      await action();
    } finally {
      busy = false;
      busyMessage = null;
      notifyListeners();
    }
  }

  Future<void> _save(AuthResponse auth) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', auth.token);
    await prefs.setInt('userId', auth.userId);
    await prefs.setString('name', auth.name);
    await prefs.setString('phone', auth.phone);
    token = auth.token;
    api.setToken(auth.token);
    user = UserModel(id: auth.userId, name: auth.name, phone: auth.phone);
  }

  bool get isLoggedIn => token != null && user != null;
}
