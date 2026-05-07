import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LanguageProvider extends ChangeNotifier {
  bool _isUrdu = false;

  bool get isUrdu => _isUrdu;

  // App start hone par saved language load karo
  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _isUrdu = prefs.getBool('is_urdu') ?? false;
    notifyListeners();
  }

  void toggleLanguage() async {
    _isUrdu = !_isUrdu;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_urdu', _isUrdu);
  }

  String t(String english, String urdu) {
    return _isUrdu ? urdu : english;
  }
}