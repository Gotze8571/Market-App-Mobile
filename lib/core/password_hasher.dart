import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Hashes passwords with PBKDF2-HMAC-SHA256 and a random per-user salt.
///
/// Stored format: `pbkdf2$<iterations>$<base64 salt>$<base64 hash>`.
class PasswordHasher {
  static const _prefix = 'pbkdf2';
  static const _saltLength = 16;

  final int iterations;
  final Random _random;

  PasswordHasher({this.iterations = 10000, Random? random})
      : _random = random ?? Random.secure();

  String hash(String password) {
    final salt = Uint8List.fromList(
      List<int>.generate(_saltLength, (_) => _random.nextInt(256)),
    );
    final derived = _pbkdf2(password, salt, iterations);
    return '$_prefix\$$iterations\$${base64Encode(salt)}\$${base64Encode(derived)}';
  }

  bool verify(String password, String stored) {
    final parts = stored.split(r'$');
    if (parts.length != 4 || parts[0] != _prefix) return false;

    final rounds = int.tryParse(parts[1]);
    if (rounds == null || rounds <= 0) return false;

    final List<int> salt;
    final List<int> expected;
    try {
      salt = base64Decode(parts[2]);
      expected = base64Decode(parts[3]);
    } on FormatException {
      return false;
    }

    final actual = _pbkdf2(password, salt, rounds);
    return _constantTimeEquals(actual, expected);
  }

  /// PBKDF2 producing a single SHA-256 block (32 bytes).
  static List<int> _pbkdf2(String password, List<int> salt, int rounds) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final result = List<int>.from(u);
    for (var i = 1; i < rounds; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < result.length; j++) {
        result[j] ^= u[j];
      }
    }
    return result;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
