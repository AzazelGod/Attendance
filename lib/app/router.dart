import 'package:attendance_check/domain/repositories/user_repository.dart';
import 'package:attendance_check/domain/repositories/auth_repository.dart';
import 'package:attendance_check/domain/models/subject_schedule.dart';
import 'package:attendance_check/presentation/views/entrance/add_info_in_account_view.dart';
import 'package:attendance_check/presentation/views/entrance/auth_view.dart';
import 'package:attendance_check/presentation/views/entrance/registr_view.dart';
import 'package:attendance_check/presentation/views/hub/hub_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_group_subjects_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_groups_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_lessons_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_schedule_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_subjects_view.dart';
import 'package:attendance_check/presentation/views/hub/services/admin/admin_users_view.dart';
import 'package:attendance_check/presentation/views/hub/qr/qr_generation_view.dart';
import 'package:attendance_check/presentation/views/hub/services/disciplines_view.dart';
import 'package:attendance_check/presentation/views/hub/services/group_list_view.dart';
import 'package:attendance_check/presentation/views/hub/services/instructions_view.dart';
import 'package:attendance_check/presentation/views/hub/services/map_view.dart';
import 'package:attendance_check/presentation/views/hub/services/magazine/magazine_view.dart';
import 'package:attendance_check/presentation/views/hub/services/magazine/tag_user_view.dart';
import 'package:attendance_check/presentation/views/hub/services/schedule_view.dart';
import 'package:attendance_check/presentation/views/hub/services/settings_view.dart';
import 'package:go_router/go_router.dart';

import 'package:attendance_check/app/routes.dart';
import 'package:provider/provider.dart';
import 'package:attendance_check/presentation/view_models/entrance/entrance_view_model.dart';

GoRouter createRouter(String initialRoute) => GoRouter(
      initialLocation: initialRoute,
      redirect: (context, state) async {
        final path = state.uri.path;
        if (path == AppRoutes.avtoriz || path == AppRoutes.register) {
          return null;
        }
        if (context.read<AuthRepository>().currentUid == null) {
          return AppRoutes.avtoriz;
        }
        if (path.startsWith('/hub/admin/')) {
          try {
            final user = await context.read<UserRepository>().currentProfile();
            if (user?.isAdmin != true) return AppRoutes.hub;
          } catch (_) {
            return AppRoutes.hub;
          }
        }
        if ((path == AppRoutes.adminGroupSubjects ||
                path == AppRoutes.adminLessons) &&
            state.extra is! String) {
          return path == AppRoutes.adminLessons
              ? AppRoutes.adminSchedule
              : AppRoutes.adminGroups;
        }
        if ((path == AppRoutes.tagUser || path == AppRoutes.qrGeneration) &&
            state.extra is! SubjectSchedule) {
          return path == AppRoutes.tagUser ? AppRoutes.magazine : AppRoutes.hub;
        }
        return null;
      },
      routes: [
        GoRoute(path: AppRoutes.hub, builder: (context, state) => HubView()),
        GoRoute(
            path: AppRoutes.register,
            builder: (context, state) => ChangeNotifierProvider(
                create: (context) => EntranceViewModel(context.read()),
                child: const RegistrView())),
        GoRoute(
            path: AppRoutes.avtoriz,
            builder: (context, state) => ChangeNotifierProvider(
                create: (context) => EntranceViewModel(context.read()),
                child: const AuthView())),
        GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => AddInfoInAccountView()),
        GoRoute(
            path: AppRoutes.schedule,
            builder: (context, state) => ScheduleView()),
        GoRoute(
            path: AppRoutes.instructions,
            builder: (context, state) => InstructionsView()),
        GoRoute(
            path: AppRoutes.groupList,
            builder: (context, state) => GroupListView()),
        GoRoute(
            path: AppRoutes.disciplines,
            builder: (context, state) => DisciplinesView()),
        GoRoute(
            path: AppRoutes.settings,
            builder: (context, state) => SettingsView()),
        GoRoute(path: AppRoutes.map, builder: (context, state) => MapView()),
        GoRoute(
            path: AppRoutes.adminUsers,
            builder: (context, state) => AdminUsersView()),
        GoRoute(
            path: AppRoutes.adminGroups,
            builder: (context, state) => AdminGroupsView()),
        GoRoute(
          path: AppRoutes.adminGroupSubjects,
          builder: (context, state) =>
              AdminGroupSubjectsView(group: state.extra as String),
        ),
        GoRoute(
            path: AppRoutes.adminSubjects,
            builder: (context, state) => AdminSubjectsView()),
        GoRoute(
            path: AppRoutes.adminSchedule,
            builder: (context, state) => AdminScheduleView()),
        GoRoute(
          path: AppRoutes.adminLessons,
          builder: (context, state) =>
              AdminLessonsView(group: state.extra as String),
        ),
        GoRoute(
            path: AppRoutes.magazine,
            builder: (context, state) => MagazineView()),
        GoRoute(
          path: AppRoutes.qrGeneration,
          builder: (context, state) {
            final subject = state.extra as SubjectSchedule;
            return QrGenerationView(subject: subject);
          },
        ),
        GoRoute(
          path: AppRoutes.tagUser,
          builder: (context, state) {
            final subject = state.extra as SubjectSchedule;
            return TagUserView(subject: subject);
          },
        ),
      ],
    );
