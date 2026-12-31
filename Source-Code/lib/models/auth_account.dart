import 'dart:convert';

class AuthAccount {
  AuthAccount({
    required this.email,
    required this.name,
    required this.passwordSalt,
    required this.passwordHash,
    required this.role,
    required this.verified,
    this.verificationCodeHash,
    this.verificationExpiry,
    this.resetCodeHash,
    this.resetExpiry,
  });

  final String email;
  final String name;
  final String passwordSalt;
  final String passwordHash;
  final String role;
  final bool verified;
  final String? verificationCodeHash;
  final DateTime? verificationExpiry;
  final String? resetCodeHash;
  final DateTime? resetExpiry;

  AuthAccount copyWith({
    String? name,
    String? passwordSalt,
    String? passwordHash,
    bool? verified,
    String? verificationCodeHash,
    DateTime? verificationExpiry,
    String? resetCodeHash,
    DateTime? resetExpiry,
    bool clearVerification = false,
    bool clearReset = false,
  }) {
    return AuthAccount(
      email: email,
      name: name ?? this.name,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role,
      verified: verified ?? this.verified,
      verificationCodeHash: clearVerification
          ? null
          : verificationCodeHash ?? this.verificationCodeHash,
      verificationExpiry: clearVerification
          ? null
          : verificationExpiry ?? this.verificationExpiry,
      resetCodeHash:
          clearReset ? null : resetCodeHash ?? this.resetCodeHash,
      resetExpiry: clearReset ? null : resetExpiry ?? this.resetExpiry,
    );
  }

  Map<String, dynamic> toJson() => {
        'email': email,
        'name': name,
        'passwordSalt': passwordSalt,
        'passwordHash': passwordHash,
        'role': role,
        'verified': verified,
        'verificationCodeHash': verificationCodeHash,
        'verificationExpiry': verificationExpiry?.toUtc().toIso8601String(),
        'resetCodeHash': resetCodeHash,
        'resetExpiry': resetExpiry?.toUtc().toIso8601String(),
      };

  factory AuthAccount.fromJson(Map<String, dynamic> json) {
    return AuthAccount(
      email: json['email'] as String,
      name: json['name'] as String,
      passwordSalt: json['passwordSalt'] as String,
      passwordHash: json['passwordHash'] as String,
      role: json['role'] as String,
      verified: json['verified'] as bool,
      verificationCodeHash: json['verificationCodeHash'] as String?,
      verificationExpiry: json['verificationExpiry'] == null
          ? null
          : DateTime.tryParse(json['verificationExpiry'] as String)?.toLocal(),
      resetCodeHash: json['resetCodeHash'] as String?,
      resetExpiry: json['resetExpiry'] == null
          ? null
          : DateTime.tryParse(json['resetExpiry'] as String)?.toLocal(),
    );
  }

  String encode() => jsonEncode(toJson());

  factory AuthAccount.decode(String value) =>
      AuthAccount.fromJson(jsonDecode(value) as Map<String, dynamic>);
}
