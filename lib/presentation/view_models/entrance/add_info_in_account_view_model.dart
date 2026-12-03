import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:attendance_check/utils/validator.dart';

class AddInfoInAccountViewModel extends ViewModel {
  final AuthRepository _auth;
  final UserRepository _usersRepository;
  final UserApp _userApp = UserApp();
  bool _isSaving = false;

  AddInfoInAccountViewModel(this._auth, this._usersRepository) {
    loadUserData();
  }

  String get email => _userApp.email;
  bool get isSaving => _isSaving;

  void setName(String value) {
    _userApp.setName(value.trim());
  }

  void setSurname(String value) {
    _userApp.setSurname(value.trim());
  }

  void setPatronymic(String value) {
    _userApp.setPatronymic(value.trim());
  }

  void setPhoneNumber(String value) {
    _userApp.setPhoneNumber(value);
  }

  void loadUserData() {
    _userApp.setEmail(_auth.currentEmail ?? '');
  }

  // Роль и группу выдаёт администратор, при регистрации они пустые
  Future<String?> validateAndSave() async {
    final error = Validator.validateRussianName(_userApp.surname, 'Фамилия') ??
        Validator.validateRussianName(_userApp.name, 'Имя') ??
        Validator.validateRussianName(_userApp.patronymic, 'Отчество',
            required: false) ??
        Validator.validatePhone(_userApp.phoneNumber);
    if (error != null) {
      return error;
    }

    _isSaving = true;
    notifyListeners();
    try {
      _userApp.setRule('');
      _userApp.setGroup('');
      await _usersRepository.saveProfile(_userApp);
      return null;
    } catch (e) {
      return 'Не удалось сохранить данные: $e';
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
