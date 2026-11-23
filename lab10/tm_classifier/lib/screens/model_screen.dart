import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../theme/app_theme.dart';

class ModelScreen extends StatelessWidget {
  const ModelScreen({super.key, required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Model')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('What it knows', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.gap),
                    Wrap(
                      spacing: AppSpacing.gap / 2,
                      runSpacing: AppSpacing.gap / 2,
                      children: [
                        for (final label in labels) Chip(label: Text(label)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.gap),
            Card(
              child: Column(
                children: [
                  _row(context, 'Classes', '${labels.length}'),
                  _row(context, 'Input size', '${Classifier.inputSize} × ${Classifier.inputSize}'),
                  _row(context, 'Model file', modelAsset.split('/').last),
                  _row(context, 'Labels file', labelsAsset.split('/').last),
                  _row(context, 'Runs', 'on this device, offline'),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.gap),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.page),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Design credit', style: theme.textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.gap / 2),
                    Text(
                      '${DesignCredit.name} by ${DesignCredit.author}, '
                      'used under ${DesignCredit.licence}.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.gap / 2),
                    Text(
                      DesignCredit.url,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.page,
        vertical: AppSpacing.gap,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: theme.textTheme.bodyMedium),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
