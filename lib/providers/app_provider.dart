import 'package:flutter/material.dart';

class AppProvider extends ChangeNotifier {
  // Navigation State
  int _currentIndex = 0;
  int get currentIndex => _currentIndex;

  void setIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  // Add more global state here (ThemeMode, User Data, etc.)
}
