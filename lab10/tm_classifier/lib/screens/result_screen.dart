import 'package:flutter/material.dart';
import '../models/classification.dart';
import '../theme/app_theme.dart';
import '../widgets/prediction_row.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.classification});

  final Classification classification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final predictions = classification.predictions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Result'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.page),
            child: Chip(
              avatar: Icon(classification.source.icon, size: 18),
              label: Text(classification.source.label),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.page),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height / 2,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radius),
                  child: Image.memory(classification.bytes, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.page),
            Text(
              'Recognised in ${classification.elapsed.inMilliseconds} ms on this device',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.gap),
            for (var i = 0; i < predictions.length; i++)
              PredictionRow(prediction: predictions[i], emphasised: i == 0),
          ],
        ),
      ),
    );
  }
}
