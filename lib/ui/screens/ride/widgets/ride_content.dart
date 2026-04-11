import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/ui/screens/ride/view_model/ride_view_model.dart';
import 'package:velobodia/ui/widgets/ride_map_widget.dart';
import 'package:velobodia/ui/theme/theme.dart';

class RideContent extends StatelessWidget {
  const RideContent({super.key});

  @override
  Widget build(BuildContext context) {
    final RideViewModel viewModel = context.watch<RideViewModel>();

    return Scaffold(body: _buildBody(context, viewModel));
  }

  Widget _buildBody(BuildContext context, RideViewModel viewModel) {
    switch (viewModel.status) {
      case RideStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case RideStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                viewModel.errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: viewModel.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      case RideStatus.success:
        return Stack(
          children: <Widget>[
            RideMapWidget(
              center: viewModel.phnomPenhCenter,
              stations: viewModel.filteredStations,
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: <Widget>[
                    const SizedBox(width: 8),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.primary),
                          boxShadow: const <BoxShadow>[
                            BoxShadow(
                              color: Color(0x1A000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextFormField(
                          initialValue: viewModel.searchQuery,
                          onChanged: viewModel.updateSearchQuery,
                          decoration: const InputDecoration(
                            hintText: 'Search station',
                            prefixIcon: Icon(Icons.search),
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
    }
  }
}
