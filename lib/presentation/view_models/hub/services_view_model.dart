import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';

class ServicesViewModel extends ViewModel {
  final UserRepository _usersRepository;
  late UserApp _userApp;
  bool _isLoading = true;

  ServicesViewModel(this._usersRepository) {
    _userApp = UserApp();
    getUserRule();
  }

  bool get isLoading => _isLoading;

  Future<void> getUserRule() async {
    try {
      final role = (await _usersRepository.currentProfile())?.rule;
      if (role != null) {
        _userApp.setRule(role);
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  bool get isTeacher {
    return _userApp.isTeacher;
  }

  bool get isAdmin {
    return _userApp.isAdmin;
  }
}
