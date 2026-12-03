import 'package:flutter_bloc/flutter_bloc.dart';
import '../data/settings_store.dart';

class Settings {
  Settings({required this.darkMode, required this.pageSize, required List<String> nationalities,
    this.saving = false, this.error}) : nationalities = List.unmodifiable(nationalities);
  final bool darkMode, saving;
  final int pageSize;
  final List<String> nationalities;
  final String? error;
}
class SettingsCubit extends Cubit<Settings> {
  SettingsCubit(this._store) : super(Settings(darkMode: _store.darkMode,
    pageSize: _store.pageSize, nationalities: _store.nationalities));
  final SettingsStore _store;
  Future<void> _change(Future<void> Function() action) async {
    if (state.saving) return;
    emit(Settings(darkMode: state.darkMode, pageSize: state.pageSize,
      nationalities: state.nationalities, saving: true));
    String? error;
    try { await action(); } catch (_) { error = 'Could not save settings. Please try again.'; }
    if (!isClosed) {
      emit(Settings(darkMode: _store.darkMode, pageSize: _store.pageSize,
        nationalities: _store.nationalities, error: error));
    }
  }
  Future<void> setDarkMode(bool value) => _change(() => _store.setDarkMode(value));
  Future<void> setPageSize(int value) => _change(() => _store.setPageSize(value));
  Future<void> setNationalities(List<String> value) => _change(() => _store.setNationalities(value));
  Future<void> reset() => _change(_store.reset);
}
