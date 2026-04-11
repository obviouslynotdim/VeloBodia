import 'package:flutter/material.dart';

class AppSettingsState extends ChangeNotifier {
  Color _accentColor = const Color(0xFFFF5948);

  Color get accentColor => _accentColor;

  void updateAccentColor(Color value) {
    _accentColor = value;
    notifyListeners();
  }
}
