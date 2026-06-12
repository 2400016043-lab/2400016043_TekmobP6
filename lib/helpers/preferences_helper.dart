// lib/helpers/preferences_helper.dart

import 'package:shared_preferences/shared_preferences.dart';

class PreferencesHelper {
  static const String _keyTotalLaporan = 'total_laporan';
  static const String _keyLastSubmit = 'last_submit_time';
  static const String _keyUserName = 'user_name';

  // Simpan nama pengguna
  static Future<void> saveUserName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyUserName, name);
  }

  // Ambil nama pengguna
  static Future<String> getUserName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyUserName) ?? 'Pengguna';
  }

  // Simpan dan increment counter total laporan
  static Future<void> incrementTotalLaporan() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getInt(_keyTotalLaporan) ?? 0;
    await prefs.setInt(_keyTotalLaporan, current + 1);
    // Simpan juga waktu submit terakhir
    await prefs.setString(_keyLastSubmit, DateTime.now().toIso8601String());
  }

  // Ambil total laporan yang pernah dibuat (dari SharedPreferences)
  static Future<int> getTotalLaporan() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyTotalLaporan) ?? 0;
  }

  // Ambil waktu submit terakhir
  static Future<String?> getLastSubmitTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyLastSubmit);
  }
}