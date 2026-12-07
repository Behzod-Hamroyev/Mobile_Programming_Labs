import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/favourites_db.dart';
import '../models/person.dart';
import 'favourites_state.dart';

class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;
  String _query = '';

  Future<void> load() async {
    final all = await _db.all();
    final shown = _query.isEmpty ? all : await _db.search(_query);
    final count = await _db.count();
    if (isClosed) return;
    emit(
      FavouritesLoaded(
        shown,
        uuids: {for (final p in all) p.uuid},
        count: count,
        query: _query,
      ),
    );
  }

  Future<void> toggle(Person person) async {
    final current = state;
    final saved = current is FavouritesLoaded
        ? current.uuids.contains(person.uuid)
        : await _db.isFavourite(person.uuid);
    if (saved) {
      await _db.remove(person.uuid);
    } else {
      await _db.add(person);
    }
    await load();
  }

  Future<void> remove(String uuid) async {
    final current = state;
    if (current is FavouritesLoaded) {
      emit(
        FavouritesLoaded(
          [
            for (final p in current.people)
              if (p.uuid != uuid) p,
          ],
          uuids: {...current.uuids}..remove(uuid),
          count: current.count - 1,
          query: current.query,
        ),
      );
    }
    await _db.remove(uuid);
    await load();
  }

  Future<void> updateNote(String uuid, String text) async {
    final note = text.trim();
    await _db.updateNote(uuid, note.isEmpty ? null : note);
    await load();
  }

  Future<void> search(String text) async {
    _query = text.trim();
    await load();
  }
}
