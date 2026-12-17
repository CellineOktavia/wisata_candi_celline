import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:encrypt/encrypt.dart' as encrypt;

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';

  bool get isSignedIn => _isSignedIn;
  String get username => _username;

  AuthProvider() {
    _loadAuthStatus();
  }

  Future<void> _loadAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    if (signedIn) {
      final encryptedUsername = prefs.getString('username') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (encryptedUsername.isNotEmpty &&
          keyString.isNotEmpty &&
          ivString.isNotEmpty) {
        try {
          final key = encrypt.Key.fromBase64(keyString);
          final iv = encrypt.IV.fromBase64(ivString);
          final encrypter = encrypt.Encrypter(encrypt.AES(key));
          _username = encrypter.decrypt64(encryptedUsername, iv: iv);
          _isSignedIn = true;
        } catch (e) {
          _isSignedIn = false;
          _username = '';
        }
      }
      notifyListeners();
    }
  }

  void signIn(String username) {
    _isSignedIn = true;
    _username = username;
    notifyListeners();
  }

  void signOut() {
    _isSignedIn = false;
    _username = '';
    notifyListeners();
  }
}