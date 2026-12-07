import 'package:flutter/material.dart';

import '../models/person.dart';
import 'person_avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({
    super.key,
    required this.person,
    required this.isFavourite,
    required this.onTap,
    required this.onToggleFavourite,
    this.onLongPress,
  });

  final Person person;
  final bool isFavourite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavourite;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: PersonAvatar(url: person.thumbnail),
    title: Text(person.fullName),
    subtitle: Text(
      person.note == null
          ? '${person.city}, ${person.country} · ${person.nat}'
          : '${person.city}, ${person.country} · ${person.nat}\n${person.note}',
    ),
    trailing: IconButton(
      tooltip: isFavourite ? 'Remove from favourites' : 'Add to favourites',
      icon: Icon(isFavourite ? Icons.star : Icons.star_border),
      color: isFavourite ? Colors.amber : null,
      onPressed: onToggleFavourite,
    ),
    onTap: onTap,
    onLongPress: onLongPress,
  );
}
