import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/settings_cubit.dart';

const nationalityCodes = ['AU', 'BR', 'CA', 'DE', 'ES', 'FR', 'GB', 'IN', 'NL', 'NO', 'TR', 'US'];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: BlocBuilder<SettingsCubit, Settings>(
        builder: (context, settings) => ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            SwitchListTile(
              title: const Text('Dark mode'),
              value: settings.darkMode,
              onChanged: cubit.setDarkMode,
            ),
            const Divider(),
            const ListTile(title: Text('People per page')),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 10, label: Text('10')),
                  ButtonSegment(value: 20, label: Text('20')),
                  ButtonSegment(value: 50, label: Text('50')),
                ],
                selected: {settings.pageSize},
                onSelectionChanged: (selection) => cubit.setPageSize(selection.first),
              ),
            ),
            const Divider(height: 32),
            ListTile(
              title: const Text('Nationalities'),
              subtitle: Text(
                settings.nationalities.isEmpty
                    ? 'None selected, so people come from every country'
                    : settings.nationalities.join(', '),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final code in nationalityCodes)
                    FilterChip(
                      label: Text(code),
                      selected: settings.nationalities.contains(code),
                      onSelected: (_) => cubit.toggleNationality(code),
                    ),
                ],
              ),
            ),
            const Divider(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: cubit.reset,
                icon: const Icon(Icons.restart_alt),
                label: const Text('Reset to defaults'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
