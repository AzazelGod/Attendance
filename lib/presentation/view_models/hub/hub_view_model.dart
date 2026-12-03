import 'package:attendance_check/presentation/view_models/view_model.dart';

class HubViewModel extends ViewModel {
  int _currentIndex = 1;
  int get currentIndex => _currentIndex;

  void updateCurrentIndex(int index) {
    _currentIndex = index;
    notifyListeners();
  }
}
