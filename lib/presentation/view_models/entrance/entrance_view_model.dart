import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/utils/validator.dart';

class EntranceViewModel extends ViewModel {
  final AuthRepository _auth;

  EntranceViewModel(this._auth);
  String _email = '';
  String _password = '';
  String _configPassword = '';
  bool _showPassword = false;
  bool _showConfirmPassword = false;

  String get email => _email;

  String get password => _password;

  String get configPassword => _configPassword;

  bool get showPassword => _showPassword;

  bool get showConfirmPassword => _showConfirmPassword;

  void setEmail(String value) {
    _email = value;
    notifyListeners();
  }

  void setPassword(String value) {
    _password = value;
    notifyListeners();
  }

  void setConfirmPassword(String value) {
    _configPassword = value;
    notifyListeners();
  }

  void setShowPassword() {
    _showPassword = !_showPassword;
    notifyListeners();
  }

  void setShowConfirmPassword() {
    _showConfirmPassword = !_showConfirmPassword;
    notifyListeners();
  }

  void clearForm() {
    _email = '';
    _password = '';
    _configPassword = '';
    _showPassword = false;
    _showConfirmPassword = false;
  }

  Future<String?> authenticate({required bool register}) async {
    if (register && _password != _configPassword) return 'Пароли не совпадают';
    final error = Validator.validateEmail(_email) ??
        Validator.validatePassword(_password);
    if (error != null) return error;
    try {
      if (register) {
        await _auth.register(_email, _password);
      } else {
        await _auth.login(_email, _password);
      }
      clearForm();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    }
  }
}
