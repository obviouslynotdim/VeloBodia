import 'package:flutter/material.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/theme/theme.dart';

/// Card displaying selected bike slot and rental details
class BookingDetailCard extends StatelessWidget {
  const BookingDetailCard({
    super.key,
    required this.slot,
    required this.duration,
    required this.onChangeTap,
  });

  final BikeSlot slot;
  final String duration;
  final VoidCallback onChangeTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFCCCCCC), width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          // Bike info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${slot.bikeName} (${slot.bikeId})',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Change button
          GestureDetector(
            onTap: onChangeTap,
            child: Text(
              'Change',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card displaying subscription/pass information
class PassCard extends StatelessWidget {
  const PassCard({super.key, required this.subscription});

  final Subscription subscription;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: <Widget>[
          // Wallet icon
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.account_balance_wallet,
              color: AppColors.primary,
              size: 36,
            ),
          ),
          const SizedBox(width: 16),
          // Pass details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Text(
                //   subscription.name,
                //   style: TextStyle(
                //     fontSize: 16,
                //     fontWeight: FontWeight.w600,
                //     color: AppColors.text,
                //   ),
                // ),
                // const SizedBox(height: 4),
                // Text(
                //   subscription.validUntil,
                //   style: TextStyle(
                //     fontSize: 12,
                //     color: AppColors.textLight,
                //   ),
                // ),
                const SizedBox(height: 2),
                Text(
                  subscription.description,
                  style: TextStyle(fontSize: 12, color: AppColors.textLight),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Checkmark icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.primary, width: 2),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: AppColors.primary, size: 24),
          ),
        ],
      ),
    );
  }
}

/// Swipe-to-ride control with slider animation
class SwipeToRideControl extends StatefulWidget {
  const SwipeToRideControl({super.key, required this.onSwipeComplete});

  final VoidCallback onSwipeComplete;

  @override
  State<SwipeToRideControl> createState() => _SwipeToRideControlState();
}

class _SwipeToRideControlState extends State<SwipeToRideControl> {
  late double _sliderValue;

  @override
  void initState() {
    super.initState();
    _sliderValue = 0;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _sliderValue += details.delta.dx / 300;
          _sliderValue = _sliderValue.clamp(0.0, 1.0);
        });

        if (_sliderValue >= 1.0) {
          widget.onSwipeComplete();
          _resetSlider();
        }
      },
      onHorizontalDragEnd: (_) {
        if (_sliderValue < 1.0) {
          _resetSlider();
        }
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(50),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            // Center label
            Text(
              'Swipe to Ride',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
            // Slider thumb
            Align(
              alignment: Alignment.centerLeft,
              child: Transform.translate(
                offset: Offset(_sliderValue * 250, 0),
                child: Container(
                  width: 56,
                  height: 48,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(40),
                    border: Border.all(color: const Color(0xFFE8E8E8), width: 2),
                  ),
                  child: Icon(
                    Icons.chevron_right,
                    color: AppColors.primary,
                    size: 28,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetSlider() {
    setState(() {
      _sliderValue = 0;
    });
  }
}
