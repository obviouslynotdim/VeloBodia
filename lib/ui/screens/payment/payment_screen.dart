import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:velobodia/model/subscription/subscription.dart';
import 'package:velobodia/ui/states/subscription_state.dart';
import 'package:velobodia/ui/theme/theme.dart';

const List<String> _monthAbbreviations = <String>[
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String _formatDate(DateTime d) =>
    '${d.day} ${_monthAbbreviations[d.month - 1]} ${d.year}';

String _formatPrice(double p) => p == p.roundToDouble()
    ? '\$${p.toInt()}'
    : '\$${p.toStringAsFixed(2)}';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key, required this.subscription});

  final Subscription subscription;

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final DateTime _startsAt = DateTime.now();
  bool _isProcessing = false;

  String get _planLabel => widget.subscription.label.split(' - ').first;

  Future<void> _pay() async {
    if (_isProcessing) return;
    setState(() => _isProcessing = true);

    final subscriptionState = context.read<SubscriptionState>();

    try {
      await Future<void>.delayed(const Duration(milliseconds: 600));

      if (!mounted) return;
      await subscriptionState.setActive(widget.subscription);

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isProcessing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: Colors.black, size: 28),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Payment',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SummaryCard(
                planLabel: _planLabel,
                startsAt: _startsAt,
                expiresAt: _startsAt.add(widget.subscription.duration),
                totalDue: widget.subscription.price,
              ),
              const SizedBox(height: 12),
              const _InfoText(),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: _PayButton(
                  isProcessing: _isProcessing,
                  onPressed: _pay,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.planLabel,
    required this.startsAt,
    required this.expiresAt,
    required this.totalDue,
  });

  final String planLabel;
  final DateTime startsAt;
  final DateTime expiresAt;
  final double totalDue;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(
            color: AppColors.primary,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: const Text(
              'Summary',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _SummaryRow(label: 'Plan', value: planLabel),
                const SizedBox(height: 12),
                _SummaryRow(label: 'Starts', value: _formatDate(startsAt)),
                const SizedBox(height: 12),
                _SummaryRow(label: 'Expires', value: _formatDate(expiresAt)),
                const SizedBox(height: 16),
                _TotalDueBox(price: totalDue),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ],
    );
  }
}

class _TotalDueBox extends StatelessWidget {
  const _TotalDueBox({required this.price});

  final double price;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE7E3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          const Text(
            'Total Due',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
          Text(
            _formatPrice(price),
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoText extends StatelessWidget {
  const _InfoText();

  @override
  Widget build(BuildContext context) {
    return const Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 12, color: Colors.black, height: 1.4),
        children: <InlineSpan>[
          TextSpan(text: 'Review your pass to confirm payment. Only '),
          TextSpan(
            text: 'one active pass',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          TextSpan(
            text:
                ' is allowed. Purchasing a second pass will overwrite the current pass.',
          ),
        ],
      ),
    );
  }
}

class _PayButton extends StatelessWidget {
  const _PayButton({required this.isProcessing, required this.onPressed});

  final bool isProcessing;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      width: 120,
      child: ElevatedButton(
        onPressed: isProcessing ? null : onPressed,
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
        child: isProcessing
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Text(
                'Pay',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
      ),
    );
  }
}
