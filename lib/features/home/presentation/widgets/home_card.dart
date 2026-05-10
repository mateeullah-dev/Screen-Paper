import 'package:flutter/material.dart';

import '../../domain/entities/home_entity.dart';

class HomeCard extends StatelessWidget {
  const HomeCard({super.key, required this.entity});

  final HomeEntity entity;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      color: colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: colorScheme.primaryContainer,
          child: Text(
            entity.title.isNotEmpty ? entity.title[0].toUpperCase() : '?',
            style: textTheme.titleMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          entity.title,
          style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        ),
        subtitle: Text(
          'ID: ${entity.id}',
          style: textTheme.bodySmall?.copyWith(color: colorScheme.outline),
        ),
        trailing: Icon(Icons.chevron_right, color: colorScheme.outline),
      ),
    );
  }
}
