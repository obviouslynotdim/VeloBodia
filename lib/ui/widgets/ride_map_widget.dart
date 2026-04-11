import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;
import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/ui/widgets/current_location_button.dart';
import 'package:velobodia/ui/widgets/ride_station_markers_widget.dart';

class RideMapWidget extends StatefulWidget {
  const RideMapWidget({
    super.key,
    required this.center,
    required this.stations,
  });

  final ll.LatLng center;
  final List<Station> stations;

  @override
  State<RideMapWidget> createState() => _RideMapWidgetState();
}

class _RideMapWidgetState extends State<RideMapWidget> {
  static const double _defaultZoom = 14.2;
  static const double _defaultRotation = 0.0;

  final fm.MapController _mapController = fm.MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        fm.FlutterMap(
          mapController: _mapController,
          options: fm.MapOptions(
            initialCenter: widget.center,
            initialZoom: _defaultZoom,
            initialRotation: _defaultRotation,
          ),
          children: <Widget>[
            fm.TileLayer(
              urlTemplate:
                  'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_nolabels/{z}/{x}/{y}{r}.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              maxZoom: 20,
              userAgentPackageName: 'com.velobodia.app',
            ),
            RideStationMarkersWidget(stations: widget.stations),
          ],
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: SafeArea(
            child: CurrentLocationButton(
              onPressed: () {
                _mapController.moveAndRotate(
                  widget.center,
                  _defaultZoom,
                  _defaultRotation,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
