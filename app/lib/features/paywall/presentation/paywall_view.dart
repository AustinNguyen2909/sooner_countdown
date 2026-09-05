import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../../app/providers.dart';

/// Offerings are configured remotely in RevenueCat so pricing and layout
/// experiments do not require an app release (technical-design.md §13.1).
/// This screen therefore renders whatever packages the current offering
/// contains rather than hard-coding the three products.
final offeringProvider = FutureProvider<Offering?>((ref) async {
  final result = await ref.watch(entitlementServiceProvider).currentOffering();
  return result.valueOrNull;
});

class PaywallView extends ConsumerWidget {
  const PaywallView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offering = ref.watch(offeringProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Sooner Premium')),
      body: offering.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => _Unavailable(error: error),
        data: (value) => value == null
            ? const _Unavailable(error: 'No offering is configured.')
            : _Offering(offering: value),
      ),
    );
  }
}

class _Offering extends ConsumerStatefulWidget {
  const _Offering({required this.offering});

  final Offering offering;

  @override
  ConsumerState<_Offering> createState() => _OfferingState();
}

class _OfferingState extends ConsumerState<_Offering> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        const Text(
          'Everything in Sooner',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        const _Benefits(),
        const SizedBox(height: 24),

        for (final package in widget.offering.availablePackages)
          Card(
            child: ListTile(
              title: Text(package.storeProduct.title),
              subtitle: Text(package.storeProduct.description),
              trailing: Text(
                package.storeProduct.priceString,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              onTap: _busy ? null : () => _purchase(package),
            ),
          ),

        if (_busy)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),

        const SizedBox(height: 8),
        TextButton(
          onPressed: _busy ? null : _restore,
          child: const Text('Restore purchases'),
        ),
      ],
    );
  }

  Future<void> _purchase(Package package) async {
    setState(() => _busy = true);
    final result = await ref.read(entitlementServiceProvider).purchase(package);
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.valueOrNull?.isPremium ?? false) {
      // A paying user must stop seeing ad requests immediately, not at next
      // launch (§13.2).
      ref.read(adsServiceProvider).disableForPremium();
      Navigator.of(context).pop();
      return;
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Purchase did not complete.')));
  }

  Future<void> _restore() async {
    setState(() => _busy = true);
    final result = await ref.read(entitlementRepositoryProvider).restore();
    if (!mounted) return;
    setState(() => _busy = false);

    if (result.valueOrNull?.isPremium ?? false) {
      ref.read(adsServiceProvider).disableForPremium();
      Navigator.of(context).pop();
    }
  }
}

class _Benefits extends StatelessWidget {
  const _Benefits();

  static const List<(IconData, String, String)> _items = [
    (
      Icons.sync,
      'Sync across devices',
      'Your countdowns on every device you own',
    ),
    (
      Icons.group_outlined,
      'Shared countdowns',
      'Count down together with anyone',
    ),
    (
      Icons.widgets_outlined,
      'Every widget style',
      'Home, Lock Screen, StandBy, watch',
    ),
    (
      Icons.bolt_outlined,
      'Live countdown',
      'A ticking countdown in the final hours',
    ),
    (
      Icons.calendar_month_outlined,
      'Calendar import',
      'Turn calendar events into countdowns',
    ),
    (Icons.block, 'No ads', 'The ad SDK is never even loaded'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final (icon, title, subtitle) in _items)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(icon),
            title: Text(title),
            subtitle: Text(subtitle),
          ),
      ],
    );
  }
}

class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Premium is not available right now.\n$error',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
