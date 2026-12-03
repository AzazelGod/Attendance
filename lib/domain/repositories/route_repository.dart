import 'package:attendance_check/domain/models/walking_route.dart';

abstract interface class RouteRepository {
  Future<WalkingRoute> walkingRouteTo(Coordinates destination);
}
