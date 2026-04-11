import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/ui/screens/subscription/view_model/subscription_view_model.dart';
import 'package:velobodia/ui/screens/subscription/widgets/subscription_content.dart';

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SubscriptionViewModel>(
      create: (context) => SubscriptionViewModel(
        subscriptionRepository: context.read<SubscriptionRepository>(),
      ),
      child: const SubscriptionContent(),
    );
  }
}
