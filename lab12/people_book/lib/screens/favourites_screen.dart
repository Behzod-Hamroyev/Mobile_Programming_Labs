import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';
import 'details_screen.dart';

class FavouritesScreen extends StatelessWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<FavouritesCubit>();
    return Scaffold(
      appBar: AppBar(title: const Text('Favourites')),
      body: BlocBuilder<FavouritesCubit, FavouritesState>(
        builder: (context, state) => switch (state) {
          FavouritesLoading() => const Center(
            child: CircularProgressIndicator(),
          ),
          FavouritesLoaded(:final people, :final count, :final query) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: 'Search by first or last name',
                    helperText: count == 1
                        ? '1 favourite saved'
                        : '$count favourites saved',
                  ),
                  onChanged: cubit.search,
                ),
              ),
              Expanded(
                child: people.isEmpty
                    ? Center(
                        child: Text(
                          query.isEmpty
                              ? 'No favourites yet. Tap the star next to a person.'
                              : 'Nobody called "$query".',
                        ),
                      )
                    : ListView.builder(
                        itemCount: people.length,
                        itemBuilder: (context, i) {
                          final person = people[i];
                          return Dismissible(
                            key: ValueKey(person.uuid),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Theme.of(context)
                                  .colorScheme
                                  .errorContainer,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 24),
                              child: const Icon(Icons.delete_outline),
                            ),
                            onDismissed: (_) => cubit.remove(person.uuid),
                            child: PersonTile(
                              person: person,
                              isFavourite: true,
                              onToggleFavourite: () => cubit.toggle(person),
                              onLongPress: () =>
                                  _editNote(context, cubit, person),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DetailsScreen(person: person),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        },
      ),
    );
  }

  Future<void> _editNote(
    BuildContext context,
    FavouritesCubit cubit,
    Person person,
  ) async {
    final controller = TextEditingController(text: person.note);
    final text = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Note for ${person.firstName}'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Met at the conference'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (text != null) await cubit.updateNote(person.uuid, text);
  }
}
