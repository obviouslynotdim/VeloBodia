import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/ui/screens/booking/booking_screen.dart';
import 'package:velobodia/ui/screens/station_detail/view_model/station_detail_view_model.dart';
import 'package:velobodia/ui/screens/station_detail/widgets/station_detail_content.dart';

class StationDetailRoutes {
  static const String root = '/';
  static const String booking = '/booking';
}

class StationDetailScreen extends StatelessWidget {
  const StationDetailScreen({
    super.key,
    required this.stationId,
  });

  final String stationId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StationDetailViewModel>(
      create: (context) => StationDetailViewModel(
        stationRepository: context.read<StationRepository>(),
        stationId: stationId,
      ),
      child: Navigator(
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case StationDetailRoutes.root:
              return MaterialPageRoute<void>(
                builder: (_) => const StationDetailContent(),
                settings: settings,
              );
            // case StationDetailRoutes.booking:
            //   final Station station =
            //       settings.arguments! as Station;
            //   return MaterialPageRoute<void>(
            //     builder: (_) => BookingScreen(station: station),
            //     settings: settings,
            //   );
          }
          return null;
        },
      ),
    );
  }
}
