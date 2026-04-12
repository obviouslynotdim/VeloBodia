import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/model/bike/bike.dart';
import 'package:velobodia/ui/screens/booking/view_model/booking_view_model.dart';
import 'package:velobodia/ui/screens/booking/widgets/booking_detail_tile.dart';
import 'package:velobodia/ui/states/ride_state.dart';
import 'package:velobodia/ui/theme/theme.dart';
import 'package:velobodia/ui/utils/animation_utils.dart';

class BookingContent extends StatelessWidget {
  const BookingContent({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingViewModel viewModel = context.watch<BookingViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(child: _buildBody(context, viewModel)),
    );
  }

  Widget _buildBody(BuildContext context, BookingViewModel viewModel) {
    switch (viewModel.status) {
      case BookingStatus.loading:
        return const Center(child: CircularProgressIndicator());

      case BookingStatus.error:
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

      case BookingStatus.success:
        if (viewModel.selectedSlot == null ||
            viewModel.activeSubscription == null ||
            viewModel.station == null) {
          return Center(
            child: Text(
              'Booking data not found',
              style: TextStyle(color: AppColors.text),
            ),
          );
        }

        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Row(
                children: <Widget>[
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context, rootNavigator: true).pop(),
                    child: Icon(Icons.arrow_back, color: AppColors.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.primary, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: <Widget>[
                            Icon(
                              Icons.search,
                              color: AppColors.textLight,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                viewModel.stationName,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.text,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: viewModel.selectedSlot!.bikeImage != null &&
                              viewModel.selectedSlot!.bikeImage!.isNotEmpty
                          ? Image.network(
                              viewModel.selectedSlot!.bikeImage!,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              height: 250,
                              errorBuilder: (context, error, stackTrace) =>
                                  Center(
                                    child: Icon(
                                      Icons.pedal_bike,
                                      color: AppColors.primary,
                                      size: 100,
                                    ),
                                  ),
                            )
                          : Center(
                              child: Icon(
                                Icons.pedal_bike,
                                color: AppColors.primary,
                                size: 100,
                              ),
                            ),
                    ),
                    const SizedBox(height: 24),

                    Text(
                      'STATION ${viewModel.stationCode.replaceFirst('STATION_', '')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Text(
                      viewModel.stationName,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 24),

                    BookingDetailCard(
                      slot: viewModel.selectedSlot!,
                      duration: viewModel.rideDurationLabel,
                      onChangeTap: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 24),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'YOUR PASS',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    PassCard(subscription: viewModel.activeSubscription!),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: SwipeToRideControl(
                onSwipeComplete: () async {
                  final slot = viewModel.selectedSlot;
                  final subscription = viewModel.activeSubscription;
                  final bike = viewModel.bikeDetails ??
                      (slot?.bikeId != null
                          ? Bike(
                              id: slot!.bikeId!,
                              name: slot.bikeName ?? 'Bike',
                              imageUrl: slot.bikeImage ?? '',
                            )
                          : null);
                  if (bike != null && subscription != null) {
                    context.read<RideState>().startRide(
                      ActiveRide(
                        bike: bike,
                        subscription: subscription,
                        startTime: DateTime.now(),
                      ),
                    );
                  }
                  viewModel.confirmRide();
                  await Future.delayed(const Duration(milliseconds: 1200));
                  if (context.mounted) Navigator.of(context).pop(true);
                },
              ),
            ),
          ],
        );
    }
  }
}
