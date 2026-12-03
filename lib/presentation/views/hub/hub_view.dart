import 'package:attendance_check/presentation/views/hub/profile_view.dart';
import 'package:attendance_check/presentation/views/hub/services_view.dart';
import 'package:attendance_check/presentation/views/hub/qr/qr_code_scan_view.dart';
import 'package:attendance_check/presentation/view_models/hub/hub_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HubView extends StatelessWidget {
  const HubView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<HubViewModel>(
      create: (context) => HubViewModel(),
      child: _DataEntryWidget(),
    );
  }
}

class _DataEntryWidget extends StatelessWidget {
  const _DataEntryWidget();

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<HubViewModel>(context);
    return Scaffold(
      body: const [
        QrCodeScanView(),
        ServicesView(),
        ProfileView()
      ][model.currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: model.currentIndex,
        onTap: (index) => model.updateCurrentIndex(index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        selectedIconTheme: IconThemeData(size: 28),
        unselectedIconTheme: IconThemeData(size: 24),
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.qr_code), label: ''),
          BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined), label: ''),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: '',
          ),
        ],
      ),
    );
  }
}
