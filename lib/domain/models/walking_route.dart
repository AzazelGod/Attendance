typedef Coordinates = ({double latitude, double longitude});

class WalkingRoute {
  const WalkingRoute(
      {required this.start,
      required this.path,
      required this.duration,
      required this.distance});

  final Coordinates start;
  final List<Coordinates> path;
  final String duration;
  final String distance;
}
