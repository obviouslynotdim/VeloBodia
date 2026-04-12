import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/model/station/station.dart';
import 'package:velobodia/ui/screens/ride/view_model/ride_view_model.dart';
import 'package:velobodia/ui/screens/ride/widgets/ride_status_view.dart';
import 'package:velobodia/ui/screens/station_detail/station_detail_screen.dart';
import 'package:velobodia/ui/states/ride_state.dart';
import 'package:velobodia/ui/widgets/ride/active_ride_banner.dart';
import 'package:velobodia/ui/widgets/ride/ride_completed_overlay.dart';
import 'package:velobodia/ui/widgets/ride/ride_map_widget.dart';
import 'package:velobodia/ui/widgets/ride/ride_unlocked_overlay.dart';
import 'package:velobodia/ui/theme/theme.dart';

// main content of ride screen, includes map, search bar, and overlays
// this is where i handle the logic for showing/hiding the unlock and completed overlays, as well as the search bar and results list
class RideContent extends StatefulWidget {
  const RideContent({super.key});

  @override
  State<RideContent> createState() => _RideContentState();
}

class _RideContentState extends State<RideContent> {
  bool _showUnlockOverlay = false;
  bool _showCompletedOverlay = false;
  bool _bannerVisible = true;
  int _overlayVersion = 0;

  @override
  Widget build(BuildContext context) {
    // i listen to ride state to show completed overlay when a ride is completed
    final RideViewModel viewModel = context.watch<RideViewModel>();
    final RideState rideState = context.watch<RideState>();

    if (rideState.rideJustCompleted) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        rideState.clearCompletion();
        _showRideCompletedOverlay();
      });
    }

    return Scaffold(body: _buildBody(context, viewModel));
  }

  Widget _buildBody(BuildContext context, RideViewModel viewModel) {
    switch (viewModel.status) {
      case RideStatus.loading:
        return const RideStatusView.loading();
      case RideStatus.error:
        return RideStatusView.error(
          errorMessage: viewModel.errorMessage,
          onRetry: viewModel.retry,
        );

      // if data loaded successfully, show the map and search UI
      case RideStatus.success:
        return Stack(
          children: <Widget>[
            RideMapWidget(
              center: viewModel.phnomPenhCenter,
              stations: viewModel.filteredStations,
              focusTarget: viewModel.focusTarget,
              focusTick: viewModel.focusTick,
              onMarkerTap: (station) =>
                  _navigateToStationDetail(context, station),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        const SizedBox(width: 8),
                        Expanded(
                          child: _SearchBar(
                            query: viewModel.searchQuery,
                            onChanged: viewModel.updateSearchQuery,
                            attachedBelow: viewModel.searchQuery
                                .trim()
                                .isNotEmpty,
                          ),
                        ),
                      ],
                    ),
                    if (viewModel.searchQuery.trim().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _SearchResultsList(
                          stations: viewModel.filteredStations,
                          onStationTap: viewModel.focusOnStation,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 16,
              child: AnimatedOpacity(
                opacity: _bannerVisible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: const ActiveRideBanner(),
              ),
            ),
            RideUnlockedOverlay(visible: _showUnlockOverlay),
            RideCompletedOverlay(visible: _showCompletedOverlay),
          ],
        );
    }
  }

  // nagigate to station detail, and show unlock overlay if ride was unlocked
  Future<void> _navigateToStationDetail(
    BuildContext context,
    Station station,
  ) async {
    setState(() {
      _bannerVisible = false;
    });

    final bool? rideUnlocked = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) => StationDetailScreen(stationId: station.id),
      ),
    );

    if (!mounted) return;

    if (rideUnlocked == true) {
      await _showRideUnlockedOverlay();
    } else {
      setState(() {
        _bannerVisible = true;
      });
    }
  }

  Future<void> _showRideCompletedOverlay() async {
    _overlayVersion++;
    final int currentVersion = _overlayVersion;

    setState(() {
      _showCompletedOverlay = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1500));

    if (!mounted || currentVersion != _overlayVersion) return;

    setState(() {
      _showCompletedOverlay = false;
    });
  }

  Future<void> _showRideUnlockedOverlay() async {
    _overlayVersion++;
    final int currentVersion = _overlayVersion;

    setState(() {
      _showUnlockOverlay = true;
    });

    await Future<void>.delayed(const Duration(milliseconds: 1500));

    if (!mounted || currentVersion != _overlayVersion) return;

    setState(() {
      _showUnlockOverlay = false;
    });

    await Future<void>.delayed(const Duration(milliseconds: 600));

    if (!mounted || currentVersion != _overlayVersion) return;

    setState(() {
      _bannerVisible = true;
    });
  }
}

// search bar widget
class _SearchBar extends StatefulWidget {
  const _SearchBar({
    required this.query,
    required this.onChanged,
    this.attachedBelow = false,
  });

  final String query;
  final ValueChanged<String> onChanged;
  final bool attachedBelow;

  @override
  State<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends State<_SearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.query);
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant _SearchBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.query != _controller.text) {
      _controller.value = TextEditingValue(
        text: widget.query,
        selection: TextSelection.collapsed(offset: widget.query.length),
      );
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  void _handleClear() {
    _controller.clear();
    widget.onChanged('');
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = widget.attachedBelow
        ? const BorderRadius.vertical(top: Radius.circular(22))
        : BorderRadius.circular(22);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius,
        border: Border.all(color: AppColors.primary),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x1A000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _controller,
        onChanged: widget.onChanged,
        decoration: InputDecoration(
          hintText: 'Search station',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _controller.text.isEmpty
              ? null
              : IconButton(
                  icon: Icon(Icons.close, color: AppColors.iconNormal),
                  onPressed: _handleClear,
                  tooltip: 'Clear',
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
    );
  }
}

// search result list
class _SearchResultsList extends StatelessWidget {
  const _SearchResultsList({
    required this.stations,
    required this.onStationTap,
  });

  final List<Station> stations;
  final ValueChanged<Station> onStationTap;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: 320),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(16),
          ),
          border: Border.all(color: AppColors.greyLight),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: Color(0x1A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: stations.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No stations found',
                  style: TextStyle(color: AppColors.textLight),
                ),
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 4),
                itemCount: stations.length,
                separatorBuilder: (_, _) =>
                    Divider(height: 1, color: AppColors.greyLight),
                itemBuilder: (BuildContext context, int index) {
                  final Station station = stations[index];
                  return ListTile(
                    onTap: () => onStationTap(station),
                    leading: Icon(Icons.pedal_bike, color: AppColors.primary),
                    title: Text(
                      station.name,
                      style: TextStyle(
                        color: AppColors.text,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      '${station.availableSlots}/${station.totalSlots} slots available',
                      style: TextStyle(color: AppColors.textLight),
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppColors.iconLight,
                    ),
                  );
                },
              ),
      ),
    );
  }
}
