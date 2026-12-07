import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Deterministic SHA-256 password hashing helper for local credential storage.
abstract final class PasswordHasher {
  /// Returns the SHA-256 hex digest of [password].
  static String hash(String password) {
    final List<int> bytes = utf8.encode(password);
    return sha256.convert(bytes).toString();
  }

  /// Verifies whether [password] matches [expectedHash].
  static bool verify(String password, String expectedHash) {
    return hash(password) == expectedHash;
  }
}
