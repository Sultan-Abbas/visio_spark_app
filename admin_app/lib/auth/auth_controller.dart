import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api_repository.dart';

/// Where the admin's sign-in stands.
enum AuthStatus {
  /// Checking a saved token at start-up.
  checking,
  signedOut,
  signedIn,
}

/// Signs the admin in against the backend (`/auth/login`) and keeps the
/// token on the device until it expires or the admin signs out.
class AuthController extends ChangeNotifier {
  AuthController({String baseUrl = apiUrl, http.Client? client})
    : _base = Uri.parse(baseUrl.endsWith('/') ? baseUrl : '$baseUrl/'),
      _client = client ?? http.Client();

  /// Already signed in, for sample data and tests, where there is no
  /// backend to sign in to.
  AuthController.offline({String name = 'admin'})
    : _base = Uri.parse('http://localhost/'),
      _client = http.Client(),
      status = AuthStatus.signedIn,
      username = name;

  static const _tokenKey = 'admin_token';
  static const _userKey = 'admin_username';
  static const _timeout = Duration(seconds: 60);

  final Uri _base;
  final http.Client _client;

  AuthStatus status = AuthStatus.checking;
  String? token;
  String? username;

  /// Shown on the login screen, e.g. after the session expired.
  String? notice;

  bool get signedIn => status == AuthStatus.signedIn;

  /// Initials for the avatar, e.g. "SU" for "sultan".
  String get initials {
    final name = (username ?? 'Admin').trim();
    return (name.length >= 2 ? name.substring(0, 2) : name).toUpperCase();
  }

  /// Restores a saved sign-in if the backend still accepts its token.
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_tokenKey);
    if (saved == null) return _setSignedOut();
    try {
      final response = await _client
          .get(_base.resolve('auth/me'), headers: _headers(saved))
          .timeout(_timeout);
      if (response.statusCode == 200) {
        token = saved;
        username = prefs.getString(_userKey) ?? _name(response.body);
        status = AuthStatus.signedIn;
        notifyListeners();
        return;
      }
      if (response.statusCode == 401) {
        await _forget();
        return _setSignedOut('Your session has expired. Please sign in again.');
      }
    } catch (e) {
      debugPrint('Could not check the saved sign-in: $e');
    }
    // Backend unreachable: keep the token and let the app show its own
    // connection error; a rejected save will bring the login back.
    token = saved;
    username = prefs.getString(_userKey);
    status = AuthStatus.signedIn;
    notifyListeners();
  }

  /// Returns an error message, or null when signed in.
  Future<String?> signIn(String user, String password) async {
    final http.Response response;
    try {
      response = await _client
          .post(
            _base.resolve('auth/login'),
            headers: const {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            body: jsonEncode({'username': user.trim(), 'password': password}),
          )
          .timeout(_timeout);
    } catch (_) {
      return "Can't reach the server. Check your internet connection.";
    }
    if (response.statusCode == 401) return 'Wrong username or password.';
    if (response.statusCode == 404) {
      return 'The server has no sign-in yet. Deploy the latest backend.';
    }
    if (response.statusCode != 200) {
      return 'Sign-in failed (error ${response.statusCode}). Try again.';
    }
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    token = body['access_token'] as String;
    username = (body['username'] as String?) ?? user.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token!);
    await prefs.setString(_userKey, username!);
    notice = null;
    status = AuthStatus.signedIn;
    notifyListeners();
    return null;
  }

  Future<void> signOut() async {
    await _forget();
    _setSignedOut();
  }

  /// Called when the backend rejects the token mid-session.
  Future<void> expire() async {
    if (!signedIn) return;
    await _forget();
    _setSignedOut('Your session has expired. Please sign in again.');
  }

  Map<String, String> _headers(String t) => {
    'Accept': 'application/json',
    'Authorization': 'Bearer $t',
  };

  static String? _name(String body) {
    try {
      return (jsonDecode(body) as Map)['username'] as String?;
    } catch (_) {
      return null;
    }
  }

  Future<void> _forget() async {
    token = null;
    username = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  void _setSignedOut([String? message]) {
    status = AuthStatus.signedOut;
    notice = message;
    notifyListeners();
  }
}
