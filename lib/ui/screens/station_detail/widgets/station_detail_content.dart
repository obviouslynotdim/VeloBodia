import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/ui/screens/booking/booking_screen.dart';
import 'package:velobodia/ui/screens/station_detail/view_model/station_detail_view_model.dart';
import 'package:velobodia/ui/screens/station_detail/widgets/station_detail_tile.dart';
import 'package:velobodia/ui/states/ride_state.dart';
import 'package:velobodia/ui/states/subscription_state.dart';
import 'package:velobodia/ui/theme/theme.dart';

class StationDetailContent extends StatelessWidget {
  const StationDetailContent({super.key});

  @override
  Widget build(BuildContext context) {
    final StationDetailViewModel viewModel =
        context.watch<StationDetailViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _buildBody(context, viewModel)),
    );
  }

  Widget _buildBody(BuildContext context, StationDetailViewModel viewModel) {
    switch (viewModel.status) {
      case StationStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case StationStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.error_outline, size: 48, color: AppColors.primary),
              const SizedBox(height: 12),
              Text(
                viewModel.errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.text),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: viewModel.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        );

      case StationStatus.success:
        final station = viewModel.station;
        if (station == null) {
          return Center(
            child: Text(
              'Station not found',
              style: TextStyle(color: AppColors.text),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Back button
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: GestureDetector(
                onTap: () => Navigator.of(context, rootNavigator: true).pop(),
                child: Icon(Icons.arrow_back, color: AppColors.text),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Station ID label
                    Text(
                      station.id.toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Station name
                    Text(
                      station.name,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Stat pills
                    Row(
                      children: <Widget>[
                        _buildAvailablePill(viewModel.availableBikes),
                        const SizedBox(width: 8),
                        _buildTotalPill(viewModel.totalSlots),
                      ],
                    ),
                    const SizedBox(height: 28),

                    // Section label
                    Text(
                      'BIKE SLOTS',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Slot list
                    BikeSlotList(
                      slots: viewModel.slots,
                      onSlotTap: (slotId) => viewModel.selectSlot(slotId),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Bottom booking panel
            if (viewModel.selectedSlot != null)
              Builder(
                builder: (context) {
                  final hasSubscription = context
                      .watch<SubscriptionState>()
                      .hasActive;
                  final hasActiveRide = context
                      .watch<RideState>()
                      .hasActiveRide;
                  final slotHasBike = !viewModel.selectedSlot!.isAvailable;

                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greyLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              Text(
                                'Selected',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textLight,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Bike - Slot ${viewModel.selectedSlot!.slotNumber}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                viewModel.selectedSlot!.isAvailable
                                    ? 'Empty'
                                    : 'Available',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: viewModel.selectedSlot!.isAvailable
                                      ? AppColors.textLight
                                      : AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 44,
                          width: 110,
                          child: ElevatedButton(
                            onPressed: slotHasBike && !hasActiveRide
                                ? () async {
                                    if (!hasSubscription) {
                                      Navigator.of(
                                        context,
                                        rootNavigator: true,
                                      ).pushNamedAndRemoveUntil(
                                        '/subscription',
                                        (route) => false,
                                      );
                                    } else if (viewModel.station != null) {
                                      final bool? rideUnlocked =
                                          await Navigator.of(
                                            context,
                                          ).push<bool>(
                                            MaterialPageRoute<bool>(
                                              builder: (context) =>
                                                  BookingScreen(
                                                    stationId:
                                                        viewModel.station!.id,
                                                    slotId: viewModel
                                                        .selectedSlot!
                                                        .id,
                                                  ),
                                            ),
                                          );

                                      if (rideUnlocked == true &&
                                          context.mounted) {
                                        Navigator.of(context).pop(true);
                                      }
                                    }
                                  }
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: slotHasBike && !hasSubscription
                                  ? AppColors.textLight
                                  : AppColors.primary,
                              foregroundColor: Colors.white,
                              disabledBackgroundColor: AppColors.primary
                                  .withValues(alpha: 0.4),
                              disabledForegroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              slotHasBike && !hasSubscription
                                  ? 'Get Pass'
                                  : 'Ride',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
          ],
        );
    }
  }

  Widget _buildAvailablePill(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.circle, color: Colors.green, size: 8),
          const SizedBox(width: 6),
          Text(
            '$count available',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalPill(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.greyLight, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.circle_outlined, color: AppColors.textLight, size: 8),
          const SizedBox(width: 6),
          Text(
            '$count Total Slots',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textLight,
            ),
          ),
        ],
      ),
    );
  }
}
