import 'package:attendance_check/presentation/view_models/hub/services/group_list_view_model.dart';
import 'package:attendance_check/presentation/widgets/hub/user_view_widget.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GroupListView extends StatelessWidget {
  const GroupListView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<GroupListViewModel>(
      create: (context) => GroupListViewModel(context.read()),
      child: _DataEntryWidget(),
    );
  }
}

class _DataEntryWidget extends StatelessWidget {
  const _DataEntryWidget();

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<GroupListViewModel>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("Список группы"),
        centerTitle: true,
      ),
      body: model.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: model.users.length, // Add itemCount
              itemBuilder: (BuildContext context, int index) {
                return UserViewWidget(user: model.users[index]);
              },
            ),
    );
  }
}
