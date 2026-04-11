import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/ui/screens/ride/view_model/ride_view_model.dart';
import 'package:velobodia/ui/screens/ride/widgets/ride_content.dart';

class RideScreen extends StatelessWidget {
  const RideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<RideViewModel>(
      create: (context) =>
          RideViewModel(stationRepository: context.read<StationRepository>()),
      child: const RideContent(),
    );
  }
}
