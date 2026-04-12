import 'package:flutter/material.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/ui/theme/theme.dart';

class BikeSlotGridTile extends StatelessWidget {
  const BikeSlotGridTile({
    super.key,
    required this.slot,
    required this.isSelected,
    this.onTap,
  });

  final BikeSlot slot;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // isAvailable = true → empty slot (no bike)
    // isAvailable = false → slot has a bike (available to ride)
    final bool hasBike = !slot.isAvailable;

    return GestureDetector(
      onTap: hasBike ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        decoration: BoxDecoration(
          color: hasBike
              ? AppColors.primary.withValues(alpha: 0.12)
              : AppColors.greyLight.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: isSelected
              ? Border.all(color: AppColors.primary, width: 2)
              : Border.all(
                  color: hasBike
                      ? AppColors.primary.withValues(alpha: 0.25)
                      : AppColors.greyLight,
                  width: 1.5,
                ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (hasBike)
              Icon(Icons.pedal_bike, color: AppColors.primary, size: 28)
            else
              Icon(Icons.drag_handle, color: AppColors.textLight, size: 22),
            const SizedBox(height: 4),
            Text(
              slot.slotNumber,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: hasBike ? AppColors.text : AppColors.textLight,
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
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 1.0,
      ),
      itemCount: slots.length,
      itemBuilder: (context, index) {
        final slot = slots[index];
        return BikeSlotGridTile(
          slot: slot,
          isSelected: slot.id == selectedSlotId,
          onTap: () => onSlotTap(slot.id),
        );
      },
    );
  }
}
