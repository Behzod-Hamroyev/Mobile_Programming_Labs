import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../cubit/people_cubit.dart';
import '../cubit/people_state.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('People'),
      actions: [
        IconButton(
          tooltip: 'Favourites',
          icon: const Icon(Icons.star_outline),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FavouritesScreen()),
          ),
        ),
        IconButton(
          tooltip: 'Settings',
          icon: const Icon(Icons.settings_outlined),
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SettingsScreen()),
          ),
        ),
      ],
    ),
    body: BlocBuilder<PeopleCubit, PeopleState>(
      builder: (context, state) => switch (state) {
        PeopleLoading() => const Center(child: CircularProgressIndicator()),
        PeopleError(:final message) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off, size: 48),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => context.read<PeopleCubit>().load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        PeopleLoaded(:final people, :final loadingMore) => RefreshIndicator(
          onRefresh: context.read<PeopleCubit>().refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: people.length + 1,
            itemBuilder: (context, i) {
              if (i < people.length) {
                final person = people[i];
                final favourites = context.watch<FavouritesCubit>().state;
                return PersonTile(
                  person: person,
                  isFavourite:
                      favourites is FavouritesLoaded &&
                      favourites.uuids.contains(person.uuid),
                  onToggleFavourite: () =>
                      context.read<FavouritesCubit>().toggle(person),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailsScreen(person: person),
                    ),
                  ),
                );
              }
              return Padding(
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: loadingMore
                      ? const CircularProgressIndicator()
                      : OutlinedButton(
                          onPressed: context.read<PeopleCubit>().loadMore,
                          child: Text('Load more (${people.length} shown)'),
                        ),
                ),
              );
            },
          ),
        ),
      },
    ),
  );
}
