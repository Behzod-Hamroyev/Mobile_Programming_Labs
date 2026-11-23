import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.labels,
    required this.error,
    required this.onStart,
    required this.onRetry,
  });

  final List<String>? labels;
  final String? error;
  final VoidCallback onStart;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labels = this.labels;
    final ready = labels != null;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.page * 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Spacer(),
              Icon(Icons.center_focus_strong_outlined,
                  size: 56, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.page),
              Text('Teach It, Ship It', style: theme.textTheme.displaySmall),
              const SizedBox(height: AppSpacing.gap),
              Text(
                'Point the camera at one of the objects this model was trained on, '
                'and it tells you what it sees. Everything runs on the phone.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.page * 1.5),
              if (ready) ...[
                Text('It recognises', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.gap),
                Wrap(
                  spacing: AppSpacing.gap / 2,
                  runSpacing: AppSpacing.gap / 2,
                  children: [
                    for (final label in labels) Chip(label: Text(label)),
                  ],
                ),
              ] else if (error != null)
                Card(
                  color: theme.colorScheme.errorContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.page),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The model did not load',
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.gap / 2),
                        Text(
                          error!,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: AppSpacing.gap),
                    Text('Loading the model…', style: theme.textTheme.bodyMedium),
                  ],
                ),
              const Spacer(),
              if (error != null)
                FilledButton(onPressed: onRetry, child: const Text('Try again'))
              else
                FilledButton(
                  onPressed: ready ? onStart : null,
                  child: const Text('Get started'),
                ),
              const SizedBox(height: AppSpacing.gap),
              Text(
                '${DesignCredit.name} by ${DesignCredit.author} · ${DesignCredit.licence}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
