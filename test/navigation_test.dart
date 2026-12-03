import 'package:attendance_check/app/router.dart';
import 'package:attendance_check/app/routes.dart';
import 'package:attendance_check/domain/models/user_app.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class _Auth extends Fake implements AuthRepository {
  @override
  String? currentUid;

  @override
  Future<void> login(String email, String password) async {
    currentUid = 'signed-in-user';
  }
}

class _Users extends Fake implements UserRepository {
  @override
  Future<UserApp?> currentProfile() async =>
      UserApp()..setRule(UserApp.ruleStudent);
}

void main() {
  testWidgets('Вход ведёт в сервисы, а админский маршрут закрыт для студента',
      (tester) async {
    final auth = _Auth();
    final router = createRouter(AppRoutes.adminUsers);
    addTearDown(router.dispose);
    await tester.pumpWidget(MultiProvider(
      providers: [
        Provider<AuthRepository>.value(value: auth),
        Provider<UserRepository>.value(value: _Users()),
      ],
      child: MaterialApp.router(routerConfig: router),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Авторизация'), findsOneWidget);
    final fields = find.byType(TextField);
    expect(tester.widget<TextField>(fields.at(1)).obscureText, isTrue);
    await tester.enterText(fields.first, 'student@example.test');
    await tester.enterText(fields.at(1), 'Exam2026!');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Сервисы'), findsOneWidget);
    router.go(AppRoutes.adminUsers);
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.uri.path, AppRoutes.hub);
  });
}
