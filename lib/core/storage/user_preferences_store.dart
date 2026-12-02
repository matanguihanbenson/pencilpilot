import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_preferences.dart';
import 'platform_preferences.dart';

/// Where the tracing preferences are kept between launches (D-078).
abstract interface class UserPreferencesStore {
  Future<UserPreferences> read();

  Future<void> write(UserPreferences preferences);
}

/// Overridden with a fake in tests.
final userPreferencesStoreProvider =
    Provider<UserPreferencesStore>((ref) => const PreferencesUserPreferencesStore());

class PreferencesUserPreferencesStore implements UserPreferencesStore {
  const PreferencesUserPreferencesStore();

  static const _key = 'preferences.tracing';

  @override
  Future<UserPreferences> read() async {
    final preferences = await platformPreferences();
    final raw = preferences?.getString(_key);
    if (raw == null) return const UserPreferences();

    try {
      return UserPreferences.tryFromJson(jsonDecode(raw)) ?? const UserPreferences();
    } on FormatException {
      // Unreadable settings fall back to the defaults rather than blocking a
      // launch on a value the user never typed.
      return const UserPreferences();
    }
  }

  @override
  Future<void> write(UserPreferences value) async {
    final preferences = await platformPreferences();
    if (preferences == null) return;

    await preferences.setString(_key, jsonEncode(value.toJson()));
  }
}
