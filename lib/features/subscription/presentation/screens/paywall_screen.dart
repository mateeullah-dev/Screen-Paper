import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../router/app_router.dart';
import '../../../auth/domain/entities/auth_state.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/subscription_entity.dart';
import '../../domain/entities/subscription_product.dart';
import '../providers/subscription_provider.dart';
import '../widgets/plan_card.dart';

class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({super.key});

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  SubscriptionPlan _selected = SubscriptionPlan.yearly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subState = ref.watch(subscriptionNotifierProvider);
    final authState = ref.watch(authNotifierProvider).valueOrNull;
    final isAuthenticated = authState is AuthAuthenticated;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Go Premium'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: kIsWeb
          ? _WebUnsupported(colorScheme: colorScheme, theme: theme)
          : !isAuthenticated
              ? _UnauthenticatedPaywall(colorScheme: colorScheme, theme: theme)
              : subState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (state) {
          if (state.isEntitled) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle,
                      size: 64, color: colorScheme.primary),
                  const SizedBox(height: 16),
                  Text('You are already subscribed!',
                      style: theme.textTheme.titleLarge),
                ],
              ),
            );
          }

          final products = state.products;
          final yearly = _findPlan(products, SubscriptionPlan.yearly);
          final monthly = _findPlan(products, SubscriptionPlan.monthly);
          final selectedProduct = _findPlan(products, _selected);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Hero icon
                Icon(Icons.workspace_premium,
                    size: 72, color: colorScheme.primary),
                const SizedBox(height: 16),

                Text(
                  'Remove Ads Forever',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Enjoy an ad-free experience on all your signed-in devices.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Plan cards
                if (yearly != null)
                  PlanCard(
                    product: yearly,
                    isSelected: _selected == SubscriptionPlan.yearly,
                    onTap: () =>
                        setState(() => _selected = SubscriptionPlan.yearly),
                    savingsBadge: _savingsBadge(yearly, monthly),
                  ),
                const SizedBox(height: 12),
                if (monthly != null)
                  PlanCard(
                    product: monthly,
                    isSelected: _selected == SubscriptionPlan.monthly,
                    onTap: () =>
                        setState(() => _selected = SubscriptionPlan.monthly),
                  ),

                const SizedBox(height: 32),

                // Trial note
                Text(
                  '1-day free trial · Cancel anytime',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),

                // CTA
                FilledButton(
                  onPressed: selectedProduct == null
                      ? null
                      : () => ref
                          .read(subscriptionNotifierProvider.notifier)
                          .purchase(selectedProduct),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    products.isEmpty
                        ? 'Loading plans…'
                        : 'Start Free Trial',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),

                const SizedBox(height: 12),

                // Restore
                TextButton(
                  onPressed: () => ref
                      .read(subscriptionNotifierProvider.notifier)
                      .restore(),
                  child: const Text('Restore Purchase'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  SubscriptionProduct? _findPlan(
    List<SubscriptionProduct> products,
    SubscriptionPlan plan,
  ) =>
      products.where((p) => p.plan == plan).firstOrNull;

  String? _savingsBadge(
    SubscriptionProduct yearly,
    SubscriptionProduct? monthly,
  ) {
    if (monthly == null || monthly.rawPrice == 0) return null;
    final annualMonthly = monthly.rawPrice * 12;
    if (annualMonthly <= 0) return null;
    final pct = ((annualMonthly - yearly.rawPrice) / annualMonthly * 100)
        .round();
    if (pct <= 0) return null;
    return 'Save $pct%';
  }
}

class _WebUnsupported extends StatelessWidget {
  const _WebUnsupported({required this.colorScheme, required this.theme});

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smartphone, size: 72, color: colorScheme.primary),
            const SizedBox(height: 24),
            Text(
              'Available on Mobile Only',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Subscriptions can only be purchased through the Android or iOS app.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnauthenticatedPaywall extends StatelessWidget {
  const _UnauthenticatedPaywall({
    required this.colorScheme,
    required this.theme,
  });

  final ColorScheme colorScheme;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          Icon(Icons.workspace_premium, size: 72, color: colorScheme.primary),
          const SizedBox(height: 24),
          Text(
            'Go Premium',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Remove ads and enjoy an ad-free experience across all your devices.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          _FeatureRow(
            icon: Icons.block,
            color: colorScheme.primary,
            label: 'No ads — ever',
          ),
          const SizedBox(height: 16),
          _FeatureRow(
            icon: Icons.devices,
            color: colorScheme.secondary,
            label: 'All signed-in devices',
          ),
          const SizedBox(height: 16),
          _FeatureRow(
            icon: Icons.cancel_outlined,
            color: colorScheme.tertiary,
            label: 'Cancel anytime',
          ),
          const SizedBox(height: 48),
          Text(
            'Sign in to choose a plan and start your free trial.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => context.push(AppRoutes.login),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Sign In to Subscribe', style: TextStyle(fontSize: 16)),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => context.push(AppRoutes.signUp),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Create Account', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(width: 16),
        Text(
          label,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                fontWeight: FontWeight.w500,
              ),
        ),
      ],
    );
  }
}
