import 'package:flutter/material.dart';
import '../models/classification.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_state.dart';
import 'result_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.history});

  final HistoryStore history;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: history,
          builder: (context, _) {
            final entries = history.entries;
            if (entries.isEmpty) {
              return const EmptyState(
                icon: Icons.history,
                title: 'Nothing recognised yet',
                message: 'Pictures you classify in this session appear here, newest first.',
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.page),
              itemCount: entries.length,
              separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.gap),
              itemBuilder: (context, i) {
                final entry = entries[i];
                return Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(AppSpacing.radius),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ResultScreen(classification: entry),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.gap),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(AppSpacing.gap),
                            child: Image.memory(
                              entry.bytes,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.gap),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(entry.top.label, style: theme.textTheme.titleMedium),
                                Text(
                                  entry.top.percent,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(entry.source.icon, color: theme.colorScheme.onSurfaceVariant),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
