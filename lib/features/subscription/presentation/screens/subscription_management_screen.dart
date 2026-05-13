import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/subscription_entity.dart';
import '../providers/subscription_provider.dart';

class SubscriptionManagementScreen extends ConsumerWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subState = ref.watch(subscriptionNotifierProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription'),
        centerTitle: true,
      ),
      body: subState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (state) {
          if (!state.isEntitled) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('No active subscription.',
                      style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () =>
                        ref.read(subscriptionNotifierProvider.notifier).refresh(),
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }

          final entity = state.entity;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Status banner
              _StatusCard(entity: entity, colorScheme: colorScheme),
              const SizedBox(height: 24),

              // Plan info
              _InfoRow(
                label: 'Plan',
                value: entity.plan == SubscriptionPlan.yearly
                    ? 'Yearly'
                    : 'Monthly',
              ),
              if (entity.renewsAt != null)
                _InfoRow(
                  label: 'Next renewal',
                  value: _fmt(entity.renewsAt!),
                ),
              if (entity.expiresAt != null)
                _InfoRow(
                  label: 'Access until',
                  value: _fmt(entity.expiresAt!),
                ),
              const SizedBox(height: 32),

              // Cancel
              OutlinedButton(
                onPressed: () =>
                    ref.read(subscriptionNotifierProvider.notifier).cancel(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: colorScheme.error,
                  side: BorderSide(color: colorScheme.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Cancel Subscription'),
              ),
              const SizedBox(height: 12),

              // Restore
              TextButton(
                onPressed: () =>
                    ref.read(subscriptionNotifierProvider.notifier).restore(),
                child: const Text('Restore Purchase'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _fmt(DateTime dt) =>
      '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.entity, required this.colorScheme});
  final SubscriptionEntity entity;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (entity.status) {
      SubscriptionStatus.active => ('Active', colorScheme.primary),
      SubscriptionStatus.trial => ('Free Trial', colorScheme.secondary),
      SubscriptionStatus.grace => ('Grace Period', colorScheme.tertiary),
      SubscriptionStatus.cancelled => ('Cancelled', colorScheme.error),
      SubscriptionStatus.expired => ('Expired', colorScheme.error),
      SubscriptionStatus.none => ('None', colorScheme.outline),
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.workspace_premium, color: color, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Premium', style: Theme.of(context).textTheme.titleMedium),
              Text(label,
                  style: TextStyle(color: color, fontWeight: FontWeight.bold)),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              )),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
