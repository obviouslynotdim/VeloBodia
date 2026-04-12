import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/ui/screens/station_detail/view_model/station_detail_view_model.dart';
import 'package:velobodia/ui/screens/station_detail/widgets/station_detail_content.dart';

class StationDetailScreen extends StatelessWidget {
  const StationDetailScreen({super.key, required this.stationId});

  final String stationId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StationDetailViewModel>(
      create: (context) => StationDetailViewModel(
        stationRepository: context.read<StationRepository>(),
        bikeRepository: context.read<BikeRepository>(),
        stationId: stationId,
      ),
      child: const StationDetailContent(),
    );
  }
}
