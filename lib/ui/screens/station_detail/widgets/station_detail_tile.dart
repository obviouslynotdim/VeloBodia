import 'package:flutter/material.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/ui/theme/theme.dart';

/// Stats card displaying a count metrics
class StatsCard extends StatelessWidget {
  const StatsCard({
    super.key,
    required this.number,
    required this.label,
    this.isHighlighted = true,
  });

  final int number;
  final String label;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isHighlighted
        ? AppColors.primary.withValues(alpha: 0.1)
        : AppColors.greyLight.withValues(alpha: 0.3);
    final Color numberColor = AppColors.text;
    final Color borderColor = isHighlighted
        ? AppColors.primary.withValues(alpha: 0.2)
        : AppColors.greyLight;

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            // Status dot
            Align(
              alignment: Alignment.topRight,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: isHighlighted ? AppColors.primary : AppColors.disabled,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              number.toString(),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.w900,
                color: numberColor,
                height: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BikeSlotTile extends StatelessWidget {
  const BikeSlotTile({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  final BikeSlot slot;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color backgroundColor = isSelected
        ? AppColors.primary.withValues(alpha: 0.15)
        : AppColors.greyLight.withValues(alpha: 0.2);
    final Color borderColor = isSelected
        ? AppColors.primary
        : AppColors.greyLight.withValues(alpha: 0.5);
    final Color iconColor = isSelected ? AppColors.primary : AppColors.text;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(Icons.pedal_bike, color: iconColor, size: 44),
            const SizedBox(height: 12),
            Text(
              slot.slotNumber,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: iconColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BikeSlotGrid extends StatelessWidget {
  const BikeSlotGrid({
    super.key,
    required this.slots,
    required this.selectedSlotId,
    required this.onSlotTap,
  });

  final List<BikeSlot> slots;
  final String? selectedSlotId;
  final Function(String) onSlotTap;

  @override
  Widget build(BuildContext context) {
    // Filter to show only bikes available for rent (occupied slots)
    final List<BikeSlot> availableSlots = slots
        .where((slot) => !slot.isAvailable)
        .toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 24,
        crossAxisSpacing: 24,
        childAspectRatio: 1.0,
      ),
      itemCount: availableSlots.length,
      itemBuilder: (context, index) {
        final BikeSlot slot = availableSlots[index];
        return BikeSlotTile(
          slot: slot,
          isSelected: selectedSlotId == slot.id,
          onTap: () => onSlotTap(slot.id),
        );
      },
    );
  }
}
