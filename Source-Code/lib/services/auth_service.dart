import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_account.dart';
import 'database_service.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

class AuthSession {
  const AuthSession({required this.email, required this.role, required this.expiresAt});
  final String email;
  final String role;
  final DateTime expiresAt;

  Map<String, dynamic> toJson() => {
        'email': email,
        'role': role,
        'expiresAt': expiresAt.toUtc().toIso8601String(),
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) => AuthSession(
        email: json['email'] as String,
        role: json['role'] as String,
        expiresAt: DateTime.parse(json['expiresAt'] as String).toLocal(),
      );
}

class AuthService {
  AuthService({
    FlutterSecureStorage? storage,
    DatabaseService? database,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _database = database ?? DatabaseService();

  static const _accountsKey = 'mealmatrix.auth.accounts';
  static const _sessionKey = 'mealmatrix.auth.session';
  static const _onboardingKey = 'mealmatrix.onboarding.complete';
  static const _iterations = 12000;

  final FlutterSecureStorage _storage;
  final DatabaseService _database;
  Future<void>? _databaseReady;
  SharedPreferences? _preferences;

  Future<AuthAccount?> findAccount(String email) async {
    final accounts = await _readAccounts();
    final normalized = canonicalEmail(email);
    for (final account in accounts) {
      if (account.email == normalized) return account;
    }
    return null;
  }

  Future<AuthSession?> restoreSession() async {
    try {
      await _ensureDatabase();
      final active = await _database.getActiveSession();
      if (active != null) {
        return AuthSession(
          email: active['email'] as String,
          role: active['role'] as String,
          expiresAt:
              DateTime.parse(active['expires_at'] as String).toLocal(),
        );
      }

      final raw = await _storage.read(key: _sessionKey);
      if (raw == null) return null;
      final legacy =
          AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      if (legacy.expiresAt.isBefore(DateTime.now())) {
        await logout();
        return null;
      }
      final account = await findAccount(legacy.email);
      if (account == null || !account.verified) {
        await logout();
        return null;
      }
      await _database.createSession(
        email: legacy.email,
        expiresAt: legacy.expiresAt,
      );
      await _storage.delete(key: _sessionKey);
      return legacy;
    } catch (_) {
      return null;
    }
  }

  Future<bool> isOnboardingComplete() async {
    final preferences = await _getPreferences();
    return preferences.getBool(_onboardingKey) ?? false;
  }

  Future<void> completeOnboarding() async {
    final preferences = await _getPreferences();
    await preferences.setBool(_onboardingKey, true);
  }

  Future<String> register({
    required String name,
    required String email,
    required String password,
    required String confirmation,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = canonicalEmail(email);
    validateName(normalizedName);
    validateEmail(normalizedEmail);
    validatePassword(password);
    if (password != confirmation) {
      throw const AuthException('Passwords do not match.');
    }

    final accounts = await _readAccounts();
    if (accounts.any((account) => account.email == normalizedEmail)) {
      throw const AuthException('An account with this email already exists.');
    }

    final salt = _randomBytes(16);
    final passwordHash = _pbkdf2(password, salt);
    final verificationCode = _randomDigits();
    final account = AuthAccount(
      email: normalizedEmail,
      name: normalizedName,
      passwordSalt: base64UrlEncode(salt),
      passwordHash: passwordHash,
      role: accounts.isEmpty ? 'admin' : 'admin',
      verified: false,
      verificationCodeHash: sha256.convert(utf8.encode(verificationCode)).toString(),
      verificationExpiry: DateTime.now().add(const Duration(minutes: 15)),
    );
    accounts.add(account);
    await _writeAccounts(accounts);
    return verificationCode;
  }

  Future<void> verifyAccount({
    required String email,
    required String code,
  }) async {
    final normalized = canonicalEmail(email);
    final accounts = await _readAccounts();
    final index = accounts.indexWhere((account) => account.email == normalized);
    if (index < 0) {
      throw const AuthException('Account not found.');
    }
    final account = accounts[index];
    if (account.verified) return;
    final suppliedHash =
        sha256.convert(utf8.encode(code.trim())).toString();
    if (account.verificationCodeHash != suppliedHash ||
        account.verificationExpiry == null ||
        account.verificationExpiry!.isBefore(DateTime.now())) {
      throw const AuthException('Verification code is invalid or expired.');
    }
    accounts[index] = account.copyWith(
      verified: true,
      clearVerification: true,
    );
    await _writeAccounts(accounts);
  }

  Future<AuthSession> login({
    required String email,
    required String password,
  }) async {
    validateEmail(canonicalEmail(email));
    final account = await findAccount(email);
    if (account == null) {
      throw const AuthException('Invalid email or password.');
    }
    if (!account.verified) {
      throw const AuthException('Verify your email before signing in.');
    }
    final salt = base64Url.decode(account.passwordSalt);
    final actual = _pbkdf2(password, salt);
    if (actual != account.passwordHash) {
      throw const AuthException('Invalid email or password.');
    }
    final session = AuthSession(
      email: account.email,
      role: account.role,
      expiresAt: DateTime.now().add(const Duration(days: 30)),
    );
    await _storage.write(
      key: _sessionKey,
      value: jsonEncode(session.toJson()),
    );
    await _ensureDatabase();
    await _database.createSession(
      email: session.email,
      expiresAt: session.expiresAt,
    );
    return session;
  }

  Future<String> requestPasswordReset(String email) async {
    final normalized = canonicalEmail(email);
    validateEmail(normalized);
    final account = await findAccount(normalized);
    if (account == null) {
      throw const AuthException('If this account exists, a reset code was created.');
    }
    final code = _randomDigits();
    final accounts = await _readAccounts();
    final index = accounts.indexWhere((item) => item.email == normalized);
    accounts[index] = account.copyWith(
      resetCodeHash: sha256.convert(utf8.encode(code)).toString(),
      resetExpiry: DateTime.now().add(const Duration(minutes: 15)),
    );
    await _writeAccounts(accounts);
    await logout();
    return code;
  }

  Future<void> resetPassword({
    required String email,
    required String code,
    required String password,
    required String confirmation,
  }) async {
    validatePassword(password);
    if (password != confirmation) {
      throw const AuthException('Passwords do not match.');
    }
    final normalized = canonicalEmail(email);
    final accounts = await _readAccounts();
    final index = accounts.indexWhere((account) => account.email == normalized);
    if (index < 0) {
      throw const AuthException('Reset code is invalid or expired.');
    }
    final account = accounts[index];
    final suppliedHash =
        sha256.convert(utf8.encode(code.trim())).toString();
    if (account.resetCodeHash != suppliedHash ||
        account.resetExpiry == null ||
        account.resetExpiry!.isBefore(DateTime.now())) {
      throw const AuthException('Reset code is invalid or expired.');
    }
    final salt = _randomBytes(16);
    accounts[index] = account.copyWith(
      passwordSalt: base64UrlEncode(salt),
      passwordHash: _pbkdf2(password, salt),
      clearReset: true,
    );
    await _writeAccounts(accounts);
    await logout();
  }

  Future<void> logout() async {
    await _storage.delete(key: _sessionKey);
    await _ensureDatabase();
    await _database.deleteSessions();
  }

  Future<void> close() async {
    await _database.close();
  }

  Future<List<AuthAccount>> _readAccounts() async {
    await _ensureDatabase();
    final databaseAccounts = await _database.getAccounts();
    final raw = await _storage.read(key: _accountsKey);
    if (databaseAccounts.isNotEmpty || raw == null || raw.isEmpty) {
      return databaseAccounts;
    }
    final values = jsonDecode(raw) as List<dynamic>;
    final legacyAccounts = values
        .map((value) => AuthAccount.decode(jsonEncode(value)))
        .toList(growable: false);
    await _database.migrateLegacyAccounts(legacyAccounts);
    return _database.getAccounts();
  }

  Future<void> _writeAccounts(List<AuthAccount> accounts) async {
    await _ensureDatabase();
    await _database.database;
    for (final account in accounts) {
      final existing = await _database.getAccountByEmail(account.email);
      if (existing == null) {
        await _database.createAccount(account);
      } else {
        await _database.updateAccount(account);
      }
    }
  }

  Future<void> _ensureDatabase() async {
    _databaseReady ??= _database.database.then((_) async {
      await _readLegacyAccounts();
    });
    await _databaseReady;
  }

  Future<void> _readLegacyAccounts() async {
    final raw = await _storage.read(key: _accountsKey);
    if (raw == null || raw.isEmpty) return;
    final values = jsonDecode(raw) as List<dynamic>;
    final legacyAccounts = values
        .map((value) => AuthAccount.decode(jsonEncode(value)))
        .toList(growable: false);
    await _database.migrateLegacyAccounts(legacyAccounts);
  }

  Future<SharedPreferences> _getPreferences() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  static String canonicalEmail(String email) {
    final trimmed = email.trim().toLowerCase();
    final at = trimmed.lastIndexOf('@');
    if (at <= 0 || at == trimmed.length - 1) return trimmed;
    final local = trimmed.substring(0, at);
    final domain = trimmed.substring(at + 1);
    return '$local@$domain';
  }

  static void validateName(String name) {
    if (name.length < 2 || name.length > 60) {
      throw const AuthException('Name must be between 2 and 60 characters.');
    }
  }

  static void validateEmail(String email) {
    final value = canonicalEmail(email);
    if (value.length > 254 ||
        !RegExp(r"^[^\s@]+@[^\s@]+\.[^\s@]+$").hasMatch(value)) {
      throw const AuthException('Enter a valid email address.');
    }
  }

  static void validatePassword(String password) {
    if (password.length < 12 || password.length > 128) {
      throw const AuthException(
        'Password must be 12 to 128 characters.',
      );
    }
    if (password.runes.any((unit) => unit == 0 || unit < 32)) {
      throw const AuthException('Password contains unsupported characters.');
    }
  }

  static int passwordStrength(String password) {
    var score = 0;
    if (password.length >= 12) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score++;
    if (score <= 1) return 1;
    if (score <= 3) return 2;
    if (score == 4) return 3;
    return 4;
  }

  static List<int> _randomBytes(int length) {
    final random = Random.secure();
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  static String _randomDigits() {
    final random = Random.secure();
    return List<String>.generate(6, (_) => random.nextInt(10).toString()).join();
  }

  static String _pbkdf2(String password, List<int> salt) {
    const length = 32;
    final passwordBytes = utf8.encode(password);
    final result = Uint8List(length);
    var offset = 0;

    for (var block = 1; offset < length; block++) {
      final index = Uint8List(4)
        ..buffer.asByteData().setUint32(0, block, Endian.big);
      var u = Hmac(sha256, passwordBytes)
          .convert(<int>[...salt, ...index])
          .bytes;
      final xor = Uint8List.fromList(u);
      for (var iteration = 1; iteration < _iterations; iteration++) {
        u = Hmac(sha256, passwordBytes).convert(u).bytes;
        for (var i = 0; i < xor.length; i++) {
          xor[i] ^= u[i];
        }
      }
      final remaining = length - offset;
      final copyLength = remaining < xor.length ? remaining : xor.length;
      result.setRange(offset, offset + copyLength, xor);
      offset += copyLength;
    }
    return base64UrlEncode(result);
  }
}
