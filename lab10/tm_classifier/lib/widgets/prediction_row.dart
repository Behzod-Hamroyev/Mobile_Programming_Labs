import 'package:flutter/material.dart';
import '../services/classifier.dart';
import '../theme/app_theme.dart';

class PredictionRow extends StatelessWidget {
  const PredictionRow({super.key, required this.prediction, this.emphasised = false});

  final Prediction prediction;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = emphasised ? theme.textTheme.titleMedium : theme.textTheme.bodyLarge;
    final colour = emphasised ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap / 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text(prediction.label, style: style)),
              Text(prediction.percent, style: style?.copyWith(color: colour)),
            ],
          ),
          const SizedBox(height: AppSpacing.gap / 2),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: prediction.confidence.clamp(0.0, 1.0),
              minHeight: emphasised ? 10 : 6,
              color: colour,
            ),
          ),
        ],
      ),
    );
  }
}
