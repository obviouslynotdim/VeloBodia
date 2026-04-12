import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/ui/screens/booking/view_model/booking_view_model.dart';
import 'package:velobodia/ui/screens/booking/widgets/booking_detail_tile.dart';
import 'package:velobodia/ui/theme/theme.dart';

class BookingContent extends StatelessWidget {
  const BookingContent({super.key});

  @override
  Widget build(BuildContext context) {
    final BookingViewModel viewModel = context.watch<BookingViewModel>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: _buildBody(context, viewModel),
      ),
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
            // Top search bar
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

            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    // Bike image area (light grey border)
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE0E0E0),
                          width: 2,
                        ),
                        borderRadius: BorderRadius.circular(8),
                        image: viewModel.selectedSlot!.bikeImage != null &&
                                viewModel.selectedSlot!.bikeImage!.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(
                                  viewModel.selectedSlot!.bikeImage!,
                                ),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: viewModel.selectedSlot!.bikeImage == null ||
                              viewModel.selectedSlot!.bikeImage!.isEmpty
                          ? Center(
                              child: Icon(
                                Icons.pedal_bike,
                                color: AppColors.primary,
                                size: 100,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(height: 24),

                    // Station code (grey, small)
                    Text(
                      'STATION ${viewModel.stationCode.replaceFirst('STATION_', '')}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textLight,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Station name (large, centered, bold)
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

                    // Booking detail card
                    BookingDetailCard(
                      slot: viewModel.selectedSlot!,
                      duration: '10 min',
                      onChangeTap: () {
                        Navigator.of(context).pop();
                      },
                    ),
                    const SizedBox(height: 24),

                    // Pass section label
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

                    // Pass card
                    PassCard(subscription: viewModel.activeSubscription!),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),

            // Bottom swipe-to-ride control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              child: SwipeToRideControl(
                onSwipeComplete: () {
                  viewModel.confirmRide();
                  // Pop twice: once for BookingScreen, once for StationDetailScreen
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        );
    }
  }
}
