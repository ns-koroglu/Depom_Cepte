

import 'package:depom_cepte/core/models/user_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:depom_cepte/core/services/database_service.dart';
import 'package:flutter/foundation.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  final DatabaseService _dbService = DatabaseService();

  UserModel? get user => _user;

  Future<void> loadUser(User authUser) async {
    try {
      
      if (_user != null && _user!.uid == authUser.id) return;

      final userData = await _dbService.getUser(authUser.id);
      if (userData != null) {
        _user = userData;
        notifyListeners();
      }
    } catch (e) {
      debugPrint("Kullanıcı verisi yüklenirken hata: $e");
      _user = null;
      notifyListeners();
    }
  }

  void clearUser() {
    _user = null;
    notifyListeners();
  }

  void setUser(UserModel user) {
    _user = user;
    notifyListeners();
  }
}
