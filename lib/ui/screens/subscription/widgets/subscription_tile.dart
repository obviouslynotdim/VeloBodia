import 'package:flutter/material.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/theme/theme.dart';

class SubscriptionTile extends StatelessWidget {
  const SubscriptionTile({
    super.key,
    required this.subscription,
    required this.isSelected,
    required this.isCurrent,
    required this.onTap,
  });

  final Subscription subscription;
  final bool isSelected;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final List<String> descriptionLines = subscription.description.split('\n');
    final String primaryLine = descriptionLines.isNotEmpty
        ? descriptionLines.first
        : '';
    final String secondaryLine = descriptionLines.length > 1
        ? descriptionLines[1]
        : '';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? AppColors.primary
                  : const Color.fromARGB(255, 196, 196, 196),
              width: isSelected ? 2 : 1.5,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (isCurrent) const _CurrentPlanStrip(),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            subscription.label,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: Colors.black,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            primaryLine,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: Colors.black,
                            ),
                          ),
                          if (secondaryLine.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 2),
                            Text(
                              secondaryLine,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    _PriceLabel(
                      price: subscription.price,
                      unit: _priceUnit(subscription.label),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _priceUnit(String label) {
    final String l = label.toLowerCase();
    if (l.contains('day')) return '/day';
    if (l.contains('month')) return '/month';
    if (l.contains('annual') || l.contains('year')) return '/year';
    return '';
  }
}

class _CurrentPlanStrip extends StatelessWidget {
  const _CurrentPlanStrip();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: AppColors.primary,
      child: const Text(
        'Current Active Plan',
        style: TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _PriceLabel extends StatelessWidget {
  const _PriceLabel({required this.price, required this.unit});

  final double price;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final String priceText = price == price.roundToDouble()
        ? '\$${price.toInt()}'
        : '\$${price.toStringAsFixed(2)}';

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        Text(
          priceText,
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            color: AppColors.primary,
            height: 1,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 4, left: 2),
          child: Text(
            unit,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ),
      ],
    );
  }
}
