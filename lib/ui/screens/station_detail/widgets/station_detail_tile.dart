import 'package:flutter/material.dart';
import 'package:velobodia/model/bike_slot/bike_slot.dart';
import 'package:velobodia/ui/theme/theme.dart';

class BikeSlotListTile extends StatelessWidget {
  const BikeSlotListTile({
    super.key,
    required this.slot,
    required this.onTap,
  });

  final BikeSlot slot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: <Widget>[
            Icon(Icons.pedal_bike, color: AppColors.primary, size: 32),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                'SLOT ${slot.slotNumber}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
            ),
            Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
            const SizedBox(width: 6),
            Text(
              'Available',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BikeSlotList extends StatelessWidget {
  const BikeSlotList({
    super.key,
    required this.slots,
    required this.onSlotTap,
  });

  final List<BikeSlot> slots;
  final Function(String) onSlotTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        for (int i = 0; i < slots.length; i++) ...<Widget>[
          BikeSlotListTile(
            slot: slots[i],
            onTap: () => onSlotTap(slots[i].id),
          ),
          if (i < slots.length - 1)
            Divider(height: 1, thickness: 1, color: AppColors.greyLight),
        ],
      ],
    );
  }
}
