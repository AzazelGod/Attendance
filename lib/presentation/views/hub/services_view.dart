import 'package:go_router/go_router.dart';
import 'package:attendance_check/app/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:attendance_check/presentation/widgets/hub/service_card.dart';
import 'package:attendance_check/presentation/view_models/hub/services_view_model.dart';

class ServicesView extends StatelessWidget {
  const ServicesView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ServicesViewModel>(
      create: (context) => ServicesViewModel(context.read()),
      child: const _DataEntryWidget(),
    );
  }
}

class _DataEntryWidget extends StatelessWidget {
  const _DataEntryWidget();

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<ServicesViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Сервисы'),
        centerTitle: true,
      ),
      body: model.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 16.0,
                  childAspectRatio: 1.5,
                ),
                children: [
                  if (model.isAdmin) ...[
                    ServiceCard(
                      color: Colors.indigo,
                      icon: Icons.manage_accounts_outlined,
                      label: 'Пользователи',
                      onTap: () => context.push(AppRoutes.adminUsers),
                    ),
                    ServiceCard(
                      color: Colors.green,
                      icon: Icons.groups_outlined,
                      label: 'Группы',
                      onTap: () => context.push(AppRoutes.adminGroups),
                    ),
                    ServiceCard(
                      color: Colors.red,
                      icon: Icons.menu_book_outlined,
                      label: 'Предметы',
                      onTap: () => context.push(AppRoutes.adminSubjects),
                    ),
                    ServiceCard(
                      color: Colors.purple,
                      icon: Icons.edit_calendar_outlined,
                      label: 'Расписание',
                      onTap: () => context.push(AppRoutes.adminSchedule),
                    ),
                  ],
                  if (!model.isTeacher && !model.isAdmin)
                    ServiceCard(
                      color: Colors.purple,
                      icon: Icons.schedule,
                      label: 'Расписания',
                      onTap: () => context.push(AppRoutes.schedule),
                    ),
                  ServiceCard(
                    color: Colors.orange,
                    icon: Icons.book,
                    label: 'Инструкция',
                    onTap: () => context.push(AppRoutes.instructions),
                  ),
                  if (!model.isTeacher && !model.isAdmin)
                    ServiceCard(
                      color: Colors.green,
                      icon: Icons.group,
                      label: 'Список группы',
                      onTap: () => context.push(AppRoutes.groupList),
                    ),
                  if (!model.isAdmin)
                    ServiceCard(
                      color: Colors.red,
                      icon: Icons.assessment,
                      label: 'Дисциплины',
                      onTap: () => context.push(AppRoutes.disciplines),
                    ),
                  ServiceCard(
                    color: Colors.black12,
                    icon: Icons.settings_outlined,
                    label: 'Настройки',
                    onTap: () => context.push(AppRoutes.settings),
                  ),
                  ServiceCard(
                    color: Colors.teal,
                    icon: Icons.map_outlined,
                    label: 'Карта',
                    onTap: () => context.push(AppRoutes.map),
                  ),
                  // Журнал: староста отмечает, студенты только смотрят
                  if (!model.isTeacher && !model.isAdmin)
                    ServiceCard(
                      color: Colors.blue,
                      icon: Icons.chrome_reader_mode_outlined,
                      label: 'Журнал',
                      onTap: () => context.push(AppRoutes.magazine),
                    ),
                ],
              ),
            ),
    );
  }
}
