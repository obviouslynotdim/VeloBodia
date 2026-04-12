import 'package:flutter/material.dart';

class RideStatusView extends StatelessWidget {
  const RideStatusView.loading({super.key})
    : isLoading = true,
      errorMessage = null,
      onRetry = null;

  const RideStatusView.error({
    super.key,
    required this.errorMessage,
    required this.onRetry,
  }) : isLoading = false;

  final bool isLoading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
          const SizedBox(height: 12),
          Text(
            errorMessage ?? 'Something went wrong.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
