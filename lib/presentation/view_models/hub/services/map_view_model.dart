import 'package:attendance_check/presentation/view_models/view_model.dart';
import 'package:attendance_check/domain/models/walking_route.dart';
import 'package:attendance_check/domain/repositories/route_repository.dart';

class MapViewModel extends ViewModel {
  static const universityAddress = 'Москва, ул. Стромынка, 20';
  static const Coordinates universityPoint =
      (latitude: 55.794259, longitude: 37.701448);
  final RouteRepository _routeRepository;
  MapViewModel(this._routeRepository);

  bool _isLoading = false;
  String? _error;
  WalkingRoute? _route;
  bool get isLoading => _isLoading;
  String? get error => _error;
  WalkingRoute? get route => _route;
  String? get routeInfo => _route == null
      ? null
      : 'Пешком: ${_route!.duration}, ${_route!.distance}';

  Future<WalkingRoute?> buildRoute() async {
    if (_isLoading) return null;
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      return _route = await _routeRepository.walkingRouteTo(universityPoint);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
