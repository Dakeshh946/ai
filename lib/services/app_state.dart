import 'package:flutter/foundation.dart';
import '../models/user_model.dart';

class AppState extends ChangeNotifier {
  UserModel? _user;
  bool _loading = false;
  String? _error;

  UserModel? get user => _user;
  bool get loading => _loading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  bool get isLocked => _user?.isLocked ?? true;

  void setUser(UserModel? user) {
    _user = user;
    notifyListeners();
  }

  void setLoading(bool v) {
    _loading = v;
    notifyListeners();
  }

  void setError(String? e) {
    _error = e;
    notifyListeners();
  }
}
