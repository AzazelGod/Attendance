import 'package:attendance_check/presentation/view_models/hub/services/map_view_model.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:yandex_mapkit/yandex_mapkit.dart';

class MapView extends StatelessWidget {
  const MapView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<MapViewModel>(
      create: (context) => MapViewModel(context.read()),
      child: const _DataEntryWidget(),
    );
  }
}

class _DataEntryWidget extends StatefulWidget {
  const _DataEntryWidget();
  @override
  State<_DataEntryWidget> createState() => _MapState();
}

class _MapState extends State<_DataEntryWidget> {
  YandexMapController? _controller;
  static final _destination = Point(
      latitude: MapViewModel.universityPoint.latitude,
      longitude: MapViewModel.universityPoint.longitude);
  Future<void> _buildRoute() async {
    final route = await context.read<MapViewModel>().buildRoute();
    final controller = _controller;
    if (!mounted || controller == null || route == null) return;
    await controller.toggleUserLayer(visible: true);
    if (!mounted) return;
    final start =
        Point(latitude: route.start.latitude, longitude: route.start.longitude);
    await controller.moveCamera(CameraUpdate.newGeometry(
        Geometry.fromBoundingBox(_boundingBox(start, _destination))));
    if (mounted) await controller.moveCamera(CameraUpdate.zoomOut());
  }

  BoundingBox _boundingBox(Point a, Point b) {
    return BoundingBox(
      northEast: Point(
        latitude: a.latitude > b.latitude ? a.latitude : b.latitude,
        longitude: a.longitude > b.longitude ? a.longitude : b.longitude,
      ),
      southWest: Point(
        latitude: a.latitude < b.latitude ? a.latitude : b.latitude,
        longitude: a.longitude < b.longitude ? a.longitude : b.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<MapViewModel>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Карта'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Перестроить маршрут',
            onPressed: model.isLoading ? null : _buildRoute,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                YandexMap(
                  mapObjects: [
                    CircleMapObject(
                        mapId: const MapObjectId('university'),
                        circle: Circle(center: _destination, radius: 40),
                        strokeColor: Colors.red,
                        strokeWidth: 3,
                        fillColor: const Color(0x55FF0000)),
                    if (model.route != null)
                      PolylineMapObject(
                          mapId: const MapObjectId('route'),
                          strokeColor: Colors.blue,
                          strokeWidth: 4,
                          polyline: Polyline(
                              points: model.route!.path
                                  .map((p) => Point(
                                      latitude: p.latitude,
                                      longitude: p.longitude))
                                  .toList())),
                  ],
                  onMapCreated: (controller) async {
                    _controller = controller;
                    await controller.moveCamera(CameraUpdate.newCameraPosition(
                        CameraPosition(target: _destination, zoom: 15)));
                    if (mounted) await _buildRoute();
                  },
                ),
                if (model.isLoading)
                  const Center(child: CircularProgressIndicator()),
              ],
            ),
          ),
          const RouteInfoWidget(),
        ],
      ),
    );
  }
}

class RouteInfoWidget extends StatelessWidget {
  const RouteInfoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final model = Provider.of<MapViewModel>(context);

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              MapViewModel.universityAddress,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (model.error != null)
              Text(model.error!,
                  style: const TextStyle(fontSize: 16, color: Colors.red))
            else if (model.routeInfo != null)
              Text(model.routeInfo!, style: const TextStyle(fontSize: 16))
            else
              const Text('Строим маршрут...', style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
