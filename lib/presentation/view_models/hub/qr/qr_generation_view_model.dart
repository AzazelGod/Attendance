import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'dart:async';
import 'dart:convert';
import 'package:attendance_check/domain/models/subject_schedule.dart';

class QrGenerationViewModel extends ViewModel {
  // Как часто меняется QR-код
  static const Duration refreshInterval = Duration(seconds: 15);

  final SubjectSchedule subject;
  late Timer _timer;
  late String _qrData;

  QrGenerationViewModel(this.subject) {
    _qrData = _buildQrData();
    _startTimer();
  }

  String get qrData => _qrData;

  // В QR кладём данные занятия и время генерации,
  // по времени студент проверяет, что код свежий
  String _buildQrData() {
    return jsonEncode({
      'type': 'attendance',
      'group': subject.group,
      'subject': subject.titleSubject,
      'classTime': subject.classTime.toIso8601String(),
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  void _startTimer() {
    _timer = Timer.periodic(refreshInterval, (timer) {
      _qrData = _buildQrData();
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }
}
