import 'package:shared_preferences/shared_preferences.dart';

/// The preferences handle both local stores use, or null where the plugin is
/// not available (web, a widget test). One helper, because the account and the
/// drawing store must answer that question the same way: no store is better than
/// a launch that fails.
Future<SharedPreferences?> platformPreferences() async {
  try {
    return await SharedPreferences.getInstance();
  } catch (_) {
    return null;
  }
}
