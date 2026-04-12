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
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: GestureDetector(
                onTap: () => Navigator.of(context, rootNavigator: true).pop(),
                child: Icon(Icons.arrow_back, color: AppColors.text),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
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

                    // Stat cards
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: _buildAvailableCard(viewModel.availableBikes),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildTotalCard(viewModel.totalSlots),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Bike slots header + legend
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          'BIKE SLOTS',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Row(
                          children: <Widget>[
                            Icon(
                              Icons.circle,
                              color: AppColors.primary,
                              size: 8,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Available',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              Icons.circle,
                              color: AppColors.greyLight,
                              size: 8,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Empty',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textLight,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Slot grid
                    BikeSlotGrid(
                      slots: viewModel.slots,
                      selectedSlotId: viewModel.selectedSlotId,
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
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.greyLight.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.greyLight,
                        width: 1.5,
                      ),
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

  Widget _buildAvailableCard(int count) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Available bikes',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Icon(Icons.circle, color: AppColors.primary, size: 10),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalCard(int count) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.greyLight, width: 1.5),
      ),
      child: Stack(
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                  height: 1.0,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total bike slots',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textLight,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Icon(Icons.circle, color: AppColors.greyLight, size: 10),
          ),
        ],
      ),
    );
  }
}
