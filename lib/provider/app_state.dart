import 'package:flutter/material.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  String? _userId;
  bool _fromWebView = false;

  bool get isLoggedIn => _isLoggedIn;
  String? get userId => _userId;
  bool get fromWebView => _fromWebView;


  void login(String userId) {
    _isLoggedIn = true;
    _userId = userId;
    notifyListeners();
  }


  void logout() {
    _isLoggedIn = false;
    _userId = null;
    notifyListeners();
  }

  void setFromWebView(bool value) {
    _fromWebView = value;
    notifyListeners();
  }

  void resetFromWebView() {
    _fromWebView = false;
    notifyListeners();
  }

}