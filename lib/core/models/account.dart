import 'package:flutter/foundation.dart';

/// How an account was created. Google sign-in arrives with the account service
/// (OD-13), so only [email] can be made in this build.
enum AccountMethod { google, email }

/// Who is using the app, when they have chosen to sign in. Guests have no
/// account at all: drawing, tracing and saving stay available with no identity
/// (D-073).
@immutable
class Account {
  const Account({
    required this.id,
    required this.email,
    required this.displayName,
    required this.method,
  });

  final String id;
  final String email;
  final String displayName;
  final AccountMethod method;

  /// What the profile avatar shows. Kept here so a profile and a comment chip
  /// cannot pick different letters for the same account.
  String get initial {
    final source = displayName.trim().isEmpty ? email.trim() : displayName.trim();
    return source.isEmpty ? '?' : String.fromCharCode(source.runes.first).toUpperCase();
  }

  String get methodLabel => switch (method) {
        AccountMethod.google => 'Google account',
        AccountMethod.email => 'Email account',
      };

  /// What the session store keeps. Written here so the model and its stored form
  /// cannot drift.
  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'email': email,
        'displayName': displayName,
        'method': method.name,
      };

  /// Null for anything that is not a complete account, which is how a damaged
  /// record becomes a guest instead of a profile with blank fields.
  static Account? tryFromJson(Object? raw) {
    if (raw is! Map) return null;

    final id = raw['id'];
    final email = raw['email'];
    final displayName = raw['displayName'];
    final method = raw['method'];
    if (id is! String || email is! String || displayName is! String) return null;

    final parsed = AccountMethod.values.where((value) => value.name == method);
    if (parsed.isEmpty) return null;

    return Account(
      id: id,
      email: email,
      displayName: displayName,
      method: parsed.first,
    );
  }
}
