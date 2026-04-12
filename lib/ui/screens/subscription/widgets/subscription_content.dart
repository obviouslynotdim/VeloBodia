import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/ui/screens/subscription/subscription_screen.dart';
import 'package:velobodia/ui/screens/subscription/view_model/subscription_view_model.dart';
import 'package:velobodia/ui/screens/subscription/widgets/subscription_tile.dart';
import 'package:velobodia/ui/states/subscription_state.dart';
import 'package:velobodia/ui/theme/theme.dart';

class SubscriptionContent extends StatelessWidget {
  const SubscriptionContent({super.key});

  @override
  Widget build(BuildContext context) {
    final SubscriptionViewModel viewModel = context
        .watch<SubscriptionViewModel>();
    final SubscriptionState subscriptionState = context
        .watch<SubscriptionState>();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Subscription',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: _buildBody(context, viewModel, subscriptionState),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    SubscriptionViewModel viewModel,
    SubscriptionState subscriptionState,
  ) {
    switch (viewModel.status) {
      case SubscriptionStatus.loading:
        return const Center(child: CircularProgressIndicator());
      case SubscriptionStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.redAccent,
              ),
              const SizedBox(height: 12),
              Text(
                viewModel.errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: viewModel.retry,
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      case SubscriptionStatus.success:
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              const _SelectAPassHeader(),
              const SizedBox(height: 20),
              ...List<Widget>.generate(viewModel.subscriptions.length, (
                int index,
              ) {
                final subscription = viewModel.subscriptions[index];
                return Padding(
                  padding: EdgeInsets.only(
                    bottom: index == viewModel.subscriptions.length - 1
                        ? 0
                        : 12,
                  ),
                  child: SubscriptionTile(
                    subscription: subscription,
                    isSelected:
                        subscription.id == viewModel.selectedSubscriptionId,
                    isCurrent: subscriptionState.isActiveId(subscription.id),
                    onTap: () =>
                        viewModel.selectSubscription(subscription.id),
                  ),
                );
              }),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  if (subscriptionState.hasActive)
                    TextButton(
                      onPressed: () =>
                          subscriptionState.clear(),
                      child: const Text(
                        'Cancel Subscription',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  _NextButton(
                    onPressed: viewModel.selectedSubscription == null
                        ? null
                        : () {
                            Navigator.of(context).pushNamed(
                              SubscriptionRoutes.payment,
                              arguments: viewModel.selectedSubscription,
                            );
                          },
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }
}

class _SelectAPassHeader extends StatelessWidget {
  const _SelectAPassHeader();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: 140,
            height: 90,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: <Widget>[
                Positioned(
                  left: 0,
                  bottom: 0,
                  child: Opacity(
                    opacity: 0.45,
                    child: Image.asset(
                      'assets/images/city_background.png',
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 2, right: 4),
                    child: Image.asset(
                      'assets/images/bike.png',
                      height: 70,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: SizedBox(
              width: 170,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text(
                    'Select a Pass',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Choose a pass to rent bikes multiple times without having to pay each time',
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.35,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextButton extends StatelessWidget {
  const _NextButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: 120,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
          disabledForegroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: const Text(
          'Next',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
