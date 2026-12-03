import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/favourites_db.dart';
import '../models/person.dart';

sealed class FavouritesState { const FavouritesState(); }
final class FavouritesLoading extends FavouritesState { const FavouritesLoading(); }
final class FavouritesError extends FavouritesState {
  const FavouritesError(this.message);
  final String message;
}
final class FavouritesLoaded extends FavouritesState {
  FavouritesLoaded(List<Person> people, Set<String> uuids, {required this.total,
    this.query = '', this.error, Map<String, String?> notes = const {}}) : notes = Map.unmodifiable(notes), people = List.unmodifiable(people), uuids = Set.unmodifiable(uuids);
  final List<Person> people;
  final Set<String> uuids;
  final int total;
  final String query;
  final String? error;
  final Map<String, String?> notes;
}
class FavouritesCubit extends Cubit<FavouritesState> {
  FavouritesCubit(this._db) : super(const FavouritesLoading());
  final FavouritesDb _db;
  String _query = '';
  Future<void> _pending = Future.value();
  // Serialize reads and writes so fast typing/toggling cannot publish stale data.
  Future<bool> _enqueue(Future<void> Function() operation) {
    final result = Completer<bool>();
    _pending = _pending.then((_) async {
      try { await operation(); result.complete(true); }
      catch (_) {
        if (!isClosed) {
          final current = state;
          if (current is FavouritesLoaded) {
            emit(FavouritesLoaded(current.people, current.uuids, total: current.total,
              query: current.query, notes: current.notes, error: 'Could not update favourites. Please retry.'));
          } else { emit(const FavouritesError('Could not open favourites. Please retry.')); }
        }
        result.complete(false);
      }
    });
    return result.future;
  }
  Future<void> _reload() async {
    final query = _query;
    final all = await _db.all();
    final people = query.isEmpty ? all : await _db.search(query);
    final total = await _db.count();
    if (!isClosed && query == _query) emit(FavouritesLoaded(people, all.map((p) => p.uuid).toSet(), total: total, query: query, notes: {for (final p in all) p.uuid: p.note}));
  }
  Future<bool> load() => _enqueue(_reload);
  Future<bool> search(String query) {
    _query = query;
    return _enqueue(_reload);
  }
  Future<bool> toggle(Person person) => _enqueue(() async {
    if (await _db.isFavourite(person.uuid)) { await _db.remove(person.uuid); }
    else { await _db.add(person); }
    await _reload();
  });
  Future<bool> remove(String uuid) => _enqueue(() async { await _db.remove(uuid); await _reload(); });
  Future<bool> updateNote(String uuid, String note) => _enqueue(() async {
    await _db.updateNote(uuid, note); await _reload();
  });
}
