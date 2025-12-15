import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  // Add your app's state variables here
  int selectedIndex = 0;

  void setSelectedIndex(int index) {
    selectedIndex = index;
    notifyListeners();
  }
}
