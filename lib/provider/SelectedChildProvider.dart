import 'package:flutter/material.dart';
import 'package:lmsv2/provider/parent_provider.dart';

class SelectedChildProvider with ChangeNotifier {
  Child? _selectedChild;

  Child? get selectedChild => _selectedChild;

  void setSelectedChild(Child child) {
    _selectedChild = child;
    notifyListeners();
  }

  void clearSelectedChild() {
    _selectedChild = null;
    notifyListeners();
  }
}
