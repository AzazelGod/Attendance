import 'package:attendance_check/domain/repositories/route_repository.dart';
import 'package:attendance_check/domain/models/walking_route.dart';
import 'package:geolocator/geolocator.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

class YandexRouteRepository implements RouteRepository {
  const YandexRouteRepository();

  @override
  Future<WalkingRoute> walkingRouteTo(Coordinates destination) async {
    final start = await _getUserPoint();
    final (session, pending) = await YandexPedestrian.requestRoutes(
      points: [
        RequestPoint(point: start, requestPointType: RequestPointType.wayPoint),
        RequestPoint(
            point: Point(
                latitude: destination.latitude,
                longitude: destination.longitude),
            requestPointType: RequestPointType.wayPoint),
      ],
      fitnessOptions:
          const FitnessOptions(avoidSteep: false, avoidStairs: false),
      timeOptions: TimeOptions(departureTime: DateTime.now()),
    );
    try {
      final result = await pending;
      if (result.error != null ||
          result.routes == null ||
          result.routes!.isEmpty) {
        throw Exception(
            'Не удалось построить маршрут: ${result.error ?? 'маршрут не найден'}');
      }
      final route = result.routes!.first;
      return WalkingRoute(
          start: (latitude: start.latitude, longitude: start.longitude),
          path: route.geometry.points
              .map((p) => (latitude: p.latitude, longitude: p.longitude))
              .toList(),
          duration: route.metadata.weight.time.text,
          distance: route.metadata.weight.walkingDistance.text);
    } finally {
      await session.close();
    }
  }

  Future<Point> _getUserPoint() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception('Включите геолокацию на телефоне');
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw Exception('Нет доступа к геолокации');
    }
    final position = await Geolocator.getCurrentPosition();
    return Point(latitude: position.latitude, longitude: position.longitude);
  }
}
