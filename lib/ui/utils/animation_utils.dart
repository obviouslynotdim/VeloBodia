import 'package:flutter/material.dart';
import 'package:velobodia/ui/theme/theme.dart';

/// Swipe to ride animation control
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
                    border: Border.all(
                      color: const Color(0xFFE8E8E8),
                      width: 2,
                    ),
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
