import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/bike/bike_repository.dart';
import 'package:velobodia/data/repositories/station/station_repository.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/ui/screens/booking/view_model/booking_view_model.dart';
import 'package:velobodia/ui/screens/booking/widgets/booking_content.dart';

class BookingScreen extends StatelessWidget {
  const BookingScreen({
    super.key,
    required this.stationId,
    required this.slotId,
    required this.subscriptionId,
  });

  final String stationId;
  final String slotId;
  final String subscriptionId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<BookingViewModel>(
      create: (context) => BookingViewModel(
        stationRepository: context.read<StationRepository>(),
        subscriptionRepository: context.read<SubscriptionRepository>(),
        bikeRepository: context.read<BikeRepository>(),
        stationId: stationId,
        slotId: slotId,
        subscriptionId: subscriptionId,
      ),
      child: const BookingContent(),
    );
  }
}
