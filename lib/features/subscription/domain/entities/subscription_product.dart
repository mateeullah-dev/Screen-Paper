import 'subscription_entity.dart';

class SubscriptionProduct {
  const SubscriptionProduct({
    required this.id,
    required this.plan,
    required this.title,
    required this.description,
    required this.price,
    required this.currencyCode,
    required this.rawPrice,
  });

  final String id;
  final SubscriptionPlan plan;
  final String title;
  final String description;
  final String price;
  final String currencyCode;
  final double rawPrice;
}
