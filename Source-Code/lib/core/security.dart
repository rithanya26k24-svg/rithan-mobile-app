import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

abstract final class SecurityUtils {
  static final Random _random = Random.secure();

  static String generateSalt({int length = 16}) {
    final bytes = List<int>.generate(length, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPassword(String password, String salt) {
    final input = utf8.encode('$salt::$password');
    return sha256.convert(input).toString();
  }

  static bool verifyPassword(String password, String salt, String expectedHash) {
    final actualHash = hashPassword(password, salt);
    if (actualHash.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < actualHash.length; i++) {
      diff |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static bool isValidEmail(String email) {
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    return regex.hasMatch(email.trim());
  }

  static bool isValidPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  static String? validatePassword(String password) {
    if (password.length < 6) {
      return 'Password must be at least 6 characters long.';
    }
    return null;
  }

  static String generateId(String prefix) {
    final ts = DateTime.now().microsecondsSinceEpoch;
    final rand = _random.nextInt(9999).toString().padLeft(4, '0');
    return '${prefix}_${ts}_$rand';
  }
}
