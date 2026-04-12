import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/data/repositories/subscription/subscription_repository.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/states/subscription_state.dart';
import 'package:velobodia/ui/screens/payment/payment_screen.dart';
import 'package:velobodia/ui/screens/subscription/view_model/subscription_view_model.dart';
import 'package:velobodia/ui/screens/subscription/widgets/subscription_content.dart';

class SubscriptionRoutes {
  static const String root = '/';
  static const String payment = '/payment';
}

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<SubscriptionViewModel>(
      create: (context) => SubscriptionViewModel(
        subscriptionRepository: context.read<SubscriptionRepository>(),
        subscriptionState: context.read<SubscriptionState>(),
      ),
      child: Navigator(
        onGenerateRoute: (RouteSettings settings) {
          switch (settings.name) {
            case SubscriptionRoutes.root:
              return MaterialPageRoute<void>(
                builder: (_) => const SubscriptionContent(),
                settings: settings,
              );
            case SubscriptionRoutes.payment:
              final Subscription subscription =
                  settings.arguments! as Subscription;
              return MaterialPageRoute<void>(
                builder: (_) => PaymentScreen(subscription: subscription),
                settings: settings,
              );
          }
          return null;
        },
      ),
    );
  }
}
