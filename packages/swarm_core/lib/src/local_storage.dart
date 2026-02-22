import 'package:shared_preferences/shared_preferences.dart';
import 'package:swarm_core/src/app_logger.dart';
import 'package:swarm_core/src/result.dart';

/// Typed wrapper around [SharedPreferences].
///
/// Provides strongly-typed get/set/remove helpers that return [Result] types
/// instead of throwing. Always initialise before use via [LocalStorage.init].
///
/// ```dart
/// await LocalStorage.init();
///
/// await LocalStorage.setString('auth_token', token);
/// final token = LocalStorage.getString('auth_token');
/// ```
abstract final class LocalStorage {
  static SharedPreferences? _prefs;

  /// Initialises the underlying [SharedPreferences] instance.
  ///
  /// Must be called once before any read/write operations, typically in
  /// `main()` before `runApp()`.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    AppLogger.debug('LocalStorage initialised', name: 'LocalStorage');
  }

  static SharedPreferences get _instance {
    assert(
      _prefs != null,
      'LocalStorage.init() must be called before any read/write operations.',
    );
    return _prefs!;
  }

  // ── String ────────────────────────────────────────────────────────────────

  /// Reads a [String] value for [key]. Returns `null` if not set.
  static String? getString(String key) => _instance.getString(key);

  /// Writes a [String] [value] for [key].
  ///
  /// Returns [Ok] on success, [Err] on failure.
  static Future<Result<void, Exception>> setString(
    String key,
    String value,
  ) async {
    try {
      await _instance.setString(key, value);
      return const Ok(null);
    } catch (e) {
      AppLogger.error('setString failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  // ── int ───────────────────────────────────────────────────────────────────

  /// Reads an [int] value for [key]. Returns `null` if not set.
  static int? getInt(String key) => _instance.getInt(key);

  /// Writes an [int] [value] for [key].
  static Future<Result<void, Exception>> setInt(
    String key,
    int value,
  ) async {
    try {
      await _instance.setInt(key, value);
      return const Ok(null);
    } catch (e) {
      AppLogger.error('setInt failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  // ── bool ──────────────────────────────────────────────────────────────────

  /// Reads a [bool] value for [key]. Returns `null` if not set.
  static bool? getBool(String key) => _instance.getBool(key);

  /// Writes a [bool] [value] for [key].
  static Future<Result<void, Exception>> setBool(
    String key,
    bool value,
  ) async {
    try {
      await _instance.setBool(key, value);
      return const Ok(null);
    } catch (e) {
      AppLogger.error('setBool failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  // ── double ────────────────────────────────────────────────────────────────

  /// Reads a [double] value for [key]. Returns `null` if not set.
  static double? getDouble(String key) => _instance.getDouble(key);

  /// Writes a [double] [value] for [key].
  static Future<Result<void, Exception>> setDouble(
    String key,
    double value,
  ) async {
    try {
      await _instance.setDouble(key, value);
      return const Ok(null);
    } catch (e) {
      AppLogger.error('setDouble failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  // ── Remove / clear ────────────────────────────────────────────────────────

  /// Removes the value for [key].
  static Future<Result<void, Exception>> remove(String key) async {
    try {
      await _instance.remove(key);
      return const Ok(null);
    } catch (e) {
      AppLogger.error('remove failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  /// Clears all stored values.
  static Future<Result<void, Exception>> clear() async {
    try {
      await _instance.clear();
      AppLogger.warn('LocalStorage cleared', name: 'LocalStorage');
      return const Ok(null);
    } catch (e) {
      AppLogger.error('clear failed', name: 'LocalStorage', error: e);
      return Err(Exception(e));
    }
  }

  /// Returns `true` if [key] exists in storage.
  static bool containsKey(String key) => _instance.containsKey(key);
}
