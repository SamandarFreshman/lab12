import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/people_api.dart';
import '../data/settings_store.dart';
import '../models/person.dart';

sealed class PeopleState { const PeopleState(); }
final class PeopleLoading extends PeopleState { const PeopleLoading(); }
final class PeopleError extends PeopleState {
  const PeopleError(this.message);
  final String message;
}
final class PeopleLoaded extends PeopleState {
  PeopleLoaded(List<Person> people, {required this.seed, required this.page,
    this.loadingMore = false, this.error}) : people = List.unmodifiable(people);
  final List<Person> people;
  final String seed;
  final int page;
  final bool loadingMore;
  final String? error;
}
class PeopleCubit extends Cubit<PeopleState> {
  PeopleCubit(this._api, this._settings) : super(const PeopleLoading());
  final PeopleApi _api;
  final SettingsStore _settings;
  int _generation = 0;
  int _pageSize = 20;
  List<String> _nats = const [];
  Future<void> load({String? seed}) async {
    final generation = ++_generation;
    emit(const PeopleLoading());
    try {
      if (seed != null) await _settings.setSeed(seed);
      final selectedSeed = seed ?? await _settings.getSeed();
      final size = _settings.pageSize;
      final nats = _settings.nationalities;
      final result = await _api.getPeople(seed: selectedSeed, results: size, nats: nats);
      if (isClosed || generation != _generation) return;
      _pageSize = size;
      _nats = nats;
      emit(PeopleLoaded(result.people, seed: result.seed, page: result.page));
    } catch (e) {
      if (!isClosed && generation == _generation) {
        emit(PeopleError(e is ApiException ? e.message : 'Could not read or save your settings. Please retry.'));
      }
    }
  }
  Future<void> refresh() => load(seed: DateTime.now().microsecondsSinceEpoch.toString());
  Future<void> loadMore() async {
    final current = state;
    if (current is! PeopleLoaded || current.loadingMore) return;
    final generation = _generation;
    emit(PeopleLoaded(current.people, seed: current.seed, page: current.page, loadingMore: true));
    try {
      final next = await _api.getPeople(seed: current.seed, page: current.page + 1,
        results: _pageSize, nats: _nats);
      if (isClosed || generation != _generation) return;
      final people = {for (final p in current.people) p.uuid: p, for (final p in next.people) p.uuid: p};
      emit(PeopleLoaded(people.values.toList(), seed: current.seed, page: next.page));
    } on ApiException catch (e) {
      if (!isClosed && generation == _generation) {
        emit(PeopleLoaded(current.people, seed: current.seed, page: current.page, error: e.message));
      }
    }
  }
}
