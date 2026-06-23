import 'package:flutter/foundation.dart';

class NavigationProvider extends ChangeNotifier {
  int _index = 0;
  int get index => _index;

  void switchTab(int i) {
    if (_index != i) {
      _index = i;
      notifyListeners();
    }
  }
}
