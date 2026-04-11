import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;

class RideMapWidget extends StatelessWidget {
  const RideMapWidget({super.key, required this.center});

  final ll.LatLng center;

  @override
  Widget build(BuildContext context) {
    return fm.FlutterMap(
      options: fm.MapOptions(initialCenter: center, initialZoom: 14.2),
      children: <Widget>[
        fm.TileLayer(
          urlTemplate:
              'https://{s}.basemaps.cartocdn.com/rastertiles/voyager_nolabels/{z}/{x}/{y}{r}.png',
          subdomains: const ['a', 'b', 'c', 'd'],
          maxZoom: 20,
          userAgentPackageName: 'com.velobodia.app',
        ),
      ],
    );
  }
}
