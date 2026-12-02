import 'package:flutter_riverpod/misc.dart';
import 'package:pencilpilot/core/models/user_preferences.dart';
import 'package:pencilpilot/core/storage/user_preferences_store.dart';
import 'package:pencilpilot/features/outline/outline_store.dart';

/// The stores a screen test gets, so a slider or a conversion never reaches a
/// platform channel. The real stores are exercised by the persistence tests.
class FakeUserPreferencesStore implements UserPreferencesStore {
  UserPreferences stored = const UserPreferences();
  int writes = 0;

  @override
  Future<UserPreferences> read() async => stored;

  @override
  Future<void> write(UserPreferences preferences) async {
    stored = preferences;
    writes++;
  }
}

class FakeOutlineStore implements OutlineStore {
  OutlineDraft? stored;
  int writes = 0;

  @override
  Future<OutlineDraft?> read() async => stored;

  @override
  Future<void> write(OutlineDraft draft) async {
    stored = draft;
    writes++;
  }
}

Override emptyUserPreferencesStoreOverride() =>
    userPreferencesStoreProvider.overrideWithValue(FakeUserPreferencesStore());

Override emptyOutlineStoreOverride() => outlineStoreProvider.overrideWithValue(FakeOutlineStore());
