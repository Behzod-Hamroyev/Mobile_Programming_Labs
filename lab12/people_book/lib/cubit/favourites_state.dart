import '../models/person.dart';

sealed class FavouritesState {
  const FavouritesState();
}

final class FavouritesLoading extends FavouritesState {
  const FavouritesLoading();
}

final class FavouritesLoaded extends FavouritesState {
  const FavouritesLoaded(
    this.people, {
    required this.uuids,
    required this.count,
    required this.query,
  });
  final List<Person> people;
  final Set<String> uuids;
  final int count;
  final String query;
}
