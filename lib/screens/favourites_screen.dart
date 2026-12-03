import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../widgets/person_tile.dart';

class FavouritesScreen extends StatefulWidget {
  const FavouritesScreen({super.key});
  @override
  State<FavouritesScreen> createState() => _FavouritesScreenState();
}
class _FavouritesScreenState extends State<FavouritesScreen> {
  final _search = TextEditingController();
  @override
  void initState() {
    super.initState();
    _search.text = switch (context.read<FavouritesCubit>().state) {
      FavouritesLoaded(:final query) => query,
      _ => '',
    };
  }
  @override
  void dispose() { _search.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favourites')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.all(20), child: TextField(controller: _search,
        decoration: InputDecoration(labelText: 'Search first or last name', prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(tooltip: 'Clear search', icon: const Icon(Icons.clear), onPressed: () {
            _search.clear(); context.read<FavouritesCubit>().search('');
          }), border: const OutlineInputBorder()),
        onChanged: context.read<FavouritesCubit>().search)),
      Expanded(child: BlocBuilder<FavouritesCubit, FavouritesState>(builder: (context, state) => switch (state) {
        FavouritesLoading() => const Center(child: CircularProgressIndicator()),
        FavouritesError(:final message) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(message), TextButton(onPressed: context.read<FavouritesCubit>().load, child: const Text('Retry'))])),
        FavouritesLoaded() => Column(children: [
          Padding(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Align(alignment: Alignment.centerLeft,
              child: Text('${state.total} saved · ${state.people.length} shown · available offline'))),
          if (state.people.isEmpty) const Expanded(child: Center(child: Text('No favourites here yet.')))
          else Expanded(child: ListView.builder(itemCount: state.people.length, itemBuilder: (context, index) {
            final person = state.people[index];
            return Dismissible(key: ValueKey(person.uuid), direction: DismissDirection.endToStart,
              background: Container(color: Theme.of(context).colorScheme.errorContainer,
                alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 24), child: const Icon(Icons.delete_outline)),
              // Commit deletion before confirming; failed writes keep the tile visible.
              confirmDismiss: (_) async {
                await context.read<FavouritesCubit>().remove(person.uuid);
                return false;
              }, child: PersonTile(person: person));
          })),
        ]),
      })),
    ]));
}
