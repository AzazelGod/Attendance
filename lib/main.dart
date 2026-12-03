import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/data/repositories/firebase_auth_repository.dart';
import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/data/repositories/firestore_user_repository.dart';
import 'package:attendance_check/domain/repositories/catalog_repository.dart';
import 'package:attendance_check/data/repositories/firestore_catalog_repository.dart';
import 'package:attendance_check/domain/repositories/schedule_repository.dart';
import 'package:attendance_check/data/repositories/firestore_schedule_repository.dart';
import 'package:attendance_check/domain/repositories/attendance_repository.dart';
import 'package:attendance_check/data/repositories/firestore_attendance_repository.dart';
import 'package:attendance_check/domain/repositories/settings_repository.dart';
import 'package:attendance_check/data/repositories/hive_settings_repository.dart';
import 'package:attendance_check/domain/repositories/route_repository.dart';
import 'package:attendance_check/data/repositories/yandex_route_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:attendance_check/app/router.dart';
import 'package:attendance_check/app/routes.dart';
import 'package:attendance_check/presentation/view_models/hub/services/setting_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('ru_RU');
  await Hive.initFlutter();
  final db = FirebaseFirestore.instance;
  final auth = FirebaseAuthRepository(FirebaseAuth.instance);
  final router =
      createRouter(auth.currentUid == null ? AppRoutes.avtoriz : AppRoutes.hub);
  runApp(MultiProvider(
    providers: [
      Provider<AuthRepository>.value(value: auth),
      Provider<UserRepository>(
          create: (context) => FirestoreUserRepository(db, context.read())),
      Provider<CatalogRepository>(
          create: (_) => FirestoreCatalogRepository(db)),
      Provider<ScheduleRepository>(
          create: (_) => FirestoreScheduleRepository(db)),
      Provider<AttendanceRepository>(
          create: (_) => FirestoreAttendanceRepository(db)),
      Provider<SettingsRepository>(create: (_) => HiveSettingsRepository()),
      Provider<RouteRepository>(create: (_) => const YandexRouteRepository()),
      ChangeNotifierProvider(
          create: (context) => SettingViewModel(context.read())),
    ],
    child: MyApp(router: router),
  ));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.router});
  final GoRouter router;

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: context.watch<SettingViewModel>().isDarkMode
            ? ThemeData.dark()
            : ThemeData.light(),
        routerConfig: router,
      );
}
