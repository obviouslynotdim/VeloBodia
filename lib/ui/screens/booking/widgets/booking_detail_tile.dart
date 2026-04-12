import 'package:flutter/material.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/theme/theme.dart';
import 'package:velobodia/ui/utils/animation_utils.dart';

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
