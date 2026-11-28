import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Authenticated, passphrase-encrypted portable backup service (`MSBK1:<b64>`).
/// Enables zero-trust encrypted local export & cloud backup without requiring
/// a central server or exposing raw financial JSON.
class BackupExportService {
  const BackupExportService();

  static const String _prefix = 'MSBK1:';

  /// Encrypts [payload] JSON using a random 16-byte salt, SHA-256 CTR-style
  /// keystream derived from [passphrase], and a SHA-256 HMAC authentication tag.
  String exportEncrypted({
    required Map<String, Object?> payload,
    required String passphrase,
    List<int>? deterministicSaltForTests,
  }) {
    final trimmedPass = passphrase.trim();
    if (trimmedPass.length < 4) {
      throw ArgumentError('Passphrase must be at least 4 characters.');
    }

    final salt = deterministicSaltForTests ?? _randomBytes(16);
    if (salt.length != 16) {
      throw ArgumentError('Salt must be exactly 16 bytes.');
    }

    final plaintext = utf8.encode(jsonEncode(payload));
    final key = _deriveKey(trimmedPass, salt);
    final ciphertext = _xorKeystream(plaintext, key, salt);
    final mac = Hmac(sha256, key).convert(<int>[...salt, ...ciphertext]).bytes;

    final envelope = <int>[...salt, ...mac, ...ciphertext];
    return '$_prefix${base64UrlEncode(envelope)}';
  }

  /// Verifies the HMAC tag and decrypts an `MSBK1:` backup string.
  /// Throws [FormatException] if the passphrase is wrong or data is tampered.
  Map<String, Object?> importEncrypted({
    required String encoded,
    required String passphrase,
  }) {
    final trimmed = encoded.trim();
    if (!trimmed.startsWith(_prefix)) {
      throw const FormatException('Invalid MindSpend backup prefix.');
    }

    final raw = base64Url.decode(trimmed.substring(_prefix.length));
    if (raw.length < 49) {
      throw const FormatException('Backup payload is truncated.');
    }

    final salt = raw.sublist(0, 16);
    final expectedMac = raw.sublist(16, 48);
    final ciphertext = raw.sublist(48);

    final key = _deriveKey(passphrase.trim(), salt);
    final actualMac = Hmac(
      sha256,
      key,
    ).convert(<int>[...salt, ...ciphertext]).bytes;

    if (!_constantTimeEquals(expectedMac, actualMac)) {
      throw const FormatException(
        'Incorrect passphrase or corrupted backup payload.',
      );
    }

    final plaintext = _xorKeystream(ciphertext, key, salt);
    final decoded = jsonDecode(utf8.decode(plaintext));
    if (decoded is! Map<Object?, Object?>) {
      throw const FormatException('Decrypted backup is not a JSON object.');
    }
    return decoded.map(
      (Object? k, Object? v) => MapEntry<String, Object?>(k.toString(), v),
    );
  }

  static List<int> _deriveKey(String passphrase, List<int> salt) {
    var digest = sha256.convert(<int>[
      ...utf8.encode(passphrase),
      ...salt,
    ]).bytes;
    for (var i = 0; i < 1000; i++) {
      digest = sha256.convert(<int>[...digest, ...salt, i & 0xFF]).bytes;
    }
    return digest;
  }

  static List<int> _xorKeystream(
    List<int> input,
    List<int> key,
    List<int> salt,
  ) {
    final out = List<int>.filled(input.length, 0);
    var offset = 0;
    var counter = 0;
    while (offset < input.length) {
      final block = sha256.convert(<int>[
        ...key,
        ...salt,
        (counter >> 24) & 0xFF,
        (counter >> 16) & 0xFF,
        (counter >> 8) & 0xFF,
        counter & 0xFF,
      ]).bytes;
      for (
        var i = 0;
        i < block.length && offset < input.length;
        i++, offset++
      ) {
        out[offset] = input[offset] ^ block[i];
      }
      counter++;
    }
    return out;
  }

  static bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static List<int> _randomBytes(int count) {
    final rng = Random.secure();
    return List<int>.generate(count, (_) => rng.nextInt(256));
  }
}
