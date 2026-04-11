import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart' as fm;
import 'package:latlong2/latlong.dart' as ll;
import 'package:velobodia/model/station/station.dart';

class RideStationMarkersWidget extends StatelessWidget {
  const RideStationMarkersWidget({
    super.key,
    required this.stations,
    this.onMarkerTap,
  });

  final List<Station> stations;
  final ValueChanged<Station>? onMarkerTap;

  @override
  Widget build(BuildContext context) {
    return fm.MarkerLayer(
      markers: stations.map((station) {
        final bool hasBike = station.availableSlots > 0;

        return fm.Marker(
          width: 43,
          height: 53,
          point: ll.LatLng(station.latitude, station.longitude),
          child: Tooltip(
            message: '${station.name} - ${station.availableSlots} bikes',
            child: GestureDetector(
              onTap: () => onMarkerTap?.call(station),
              child: _StationPin(
                count: station.availableSlots,
                color: hasBike
                    ? const Color(0xFFFF5948)
                    : const Color(0xFF4A4A4A),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _StationPin extends StatelessWidget {
  const _StationPin({required this.count, required this.color});

  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        const SizedBox(width: 2, height: 2),
        Transform.translate(
          offset: const Offset(2, 3),
          child: Icon(Icons.location_on, color: color, size: 52),
        ),
        Positioned(
          top: 10,
          left: 15,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD1D5DB), width: 1),
            ),
            alignment: Alignment.center,
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF111827),
                height: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
