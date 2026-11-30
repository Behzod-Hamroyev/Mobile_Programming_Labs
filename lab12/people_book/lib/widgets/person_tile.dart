import 'package:flutter/material.dart';
import '../models/person.dart';
import 'person_avatar.dart';

class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person, required this.onTap});

  final Person person;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: PersonAvatar(url: person.thumbnail),
    title: Text(person.fullName),
    subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
    onTap: onTap,
  );
}
