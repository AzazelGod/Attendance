import 'package:attendance_check/domain/models/schedule_template.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/presentation/view_models/entrance/add_info_in_account_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

class _Auth extends Fake implements AuthRepository {
  @override
  String get currentEmail => 'new-user@example.test';
}

class _Users extends Fake implements UserRepository {
  UserApp? savedProfile;
  @override
  Future<void> saveProfile(UserApp user) async => savedProfile = user;
}

void main() {
  test('Регистрация проверяет телефон и сохраняет профиль без роли и группы',
      () async {
    final users = _Users();
    final model = AddInfoInAccountViewModel(_Auth(), users)
      ..setSurname('Иванов')
      ..setName('Иван')
      ..setPhoneNumber('+7');
    expect(await model.validateAndSave(), isNotNull);
    expect(users.savedProfile, isNull);
    model.setPhoneNumber('+7 952 000 00 00');
    expect(await model.validateAndSave(), isNull);
    final profile = users.savedProfile!;
    expect(profile.email, 'new-user@example.test');
    expect(profile.hasRule, isFalse);
    expect(profile.group, isEmpty);
  });

  test('Шаблон чередует недели от начала семестра и включает последнюю дату',
      () {
    final template = ScheduleTemplate.fromMap('БИСО-01-23', {
      'semesterStart': '2026-09-01', // вторник первой недели
      'semesterEnd': '2026-09-22',
      'lessons': [
        {'subjectTitle': 'Физика', 'week': 1, 'weekday': 2, 'pair': 1},
        {'subjectTitle': 'Математика', 'week': 2, 'weekday': 2, 'pair': 2},
      ],
    });
    final generated = template.occurrencesFrom(DateTime(2026, 9, 2));
    expect(generated.map((item) => (item.$1.subjectTitle, item.$2)), [
      ('Математика', DateTime(2026, 9, 8, 10, 40)),
      ('Физика', DateTime(2026, 9, 15, 9)),
      ('Математика', DateTime(2026, 9, 22, 10, 40)),
    ]);
  });
}
