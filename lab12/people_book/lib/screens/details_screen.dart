import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/favourites_cubit.dart';
import '../cubit/favourites_state.dart';
import '../models/person.dart';
import '../widgets/person_avatar.dart';

const _months = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});

  final Person person;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final b = person.birthday;
    return Scaffold(
      appBar: AppBar(
        title: Text(person.fullName),
        actions: [
          BlocBuilder<FavouritesCubit, FavouritesState>(
            builder: (context, state) {
              final saved =
                  state is FavouritesLoaded &&
                  state.uuids.contains(person.uuid);
              return IconButton(
                tooltip: saved ? 'Remove from favourites' : 'Add to favourites',
                icon: Icon(saved ? Icons.star : Icons.star_border),
                color: saved ? Colors.amber : null,
                onPressed: () => context.read<FavouritesCubit>().toggle(person),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(child: PersonAvatar(url: person.picture, size: 160)),
          const SizedBox(height: 16),
          Text(
            person.fullName,
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: Text(person.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone_outlined),
            title: Text(person.phone),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text('${person.city}, ${person.country}'),
            subtitle: Text('Postcode ${person.postcode} · ${person.nat}'),
          ),
          ListTile(
            leading: const Icon(Icons.cake_outlined),
            title: Text('${b.day} ${_months[b.month - 1]} ${b.year}'),
            subtitle: Text('${person.age} years old'),
          ),
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text('${person.latitude}, ${person.longitude}'),
            subtitle: const Text('Coordinates'),
          ),
          if (person.idValue != null)
            ListTile(
              leading: const Icon(Icons.badge_outlined),
              title: Text(person.idValue!),
            ),
        ],
      ),
    );
  }
}
