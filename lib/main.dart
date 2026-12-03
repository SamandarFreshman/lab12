import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final settings = SettingsStore(await SharedPreferences.getInstance());
    await settings.getSeed();
    final desktop = Platform.isLinux || Platform.isWindows;
    if (desktop) sqfliteFfiInit();
    final db = await FavouritesDb.open(factory: desktop ? databaseFactoryFfi : null);
    runApp(PeopleBookApp(settings: settings, db: db));
  } catch (_) {
    runApp(MaterialApp(home: Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('Could not open local storage.'),
      FilledButton(onPressed: main, child: const Text('Retry')),
    ])))));
  }
}
class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({super.key, required this.settings, required this.db, this.api});
  final SettingsStore settings;
  final FavouritesDb db;
  final PeopleApi? api;
  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(providers: [
    RepositoryProvider<SettingsStore>.value(value: settings),
    RepositoryProvider<FavouritesDb>.value(value: db),
    RepositoryProvider<PeopleApi>(create: (_) => api ?? PeopleApi(), dispose: (api) => api.close()),
  ], child: MultiBlocProvider(providers: [
    BlocProvider(create: (_) => SettingsCubit(settings)),
    BlocProvider(create: (_) => FavouritesCubit(db)..load()),
    BlocProvider(create: (context) => PeopleCubit(context.read<PeopleApi>(), settings)..load()),
  ], child: BlocListener<SettingsCubit, Settings>(
    listenWhen: (previous, current) => previous.saving && !current.saving && current.error == null,
    listener: (context, settings) => context.read<PeopleCubit>().load(),
    child: BlocBuilder<SettingsCubit, Settings>(builder: (context, settings) => MaterialApp(
      title: 'People Book', debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff27675c)), useMaterial3: true),
      darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff72cbb6), brightness: Brightness.dark), useMaterial3: true),
      themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) => BlocListener<FavouritesCubit, FavouritesState>(
        listener: (context, state) {
          final message = switch (state) { FavouritesError(:final message) => message,
            FavouritesLoaded(:final error) => error, _ => null };
          if (message != null) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }, child: child!),
      home: const PeopleScreen(),
    )),
  )));
}
