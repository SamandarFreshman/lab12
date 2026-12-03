import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/people_cubit.dart';
import '../widgets/person_tile.dart';
import 'favourites_screen.dart';
import 'settings_screen.dart';

class PeopleScreen extends StatelessWidget {
  const PeopleScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('People Book'), actions: [
      IconButton(tooltip: 'Favourites', icon: const Icon(Icons.star_outline), onPressed: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FavouritesScreen()))),
      IconButton(tooltip: 'Settings', icon: const Icon(Icons.tune), onPressed: () =>
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SettingsScreen()))),
    ]),
    body: BlocBuilder<PeopleCubit, PeopleState>(builder: (context, state) => switch (state) {
      PeopleLoading() => const Center(child: CircularProgressIndicator()),
      PeopleError(:final message) => Center(child: Padding(padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.cloud_off_outlined, size: 48), const SizedBox(height: 16),
          Text(message, textAlign: TextAlign.center), const SizedBox(height: 16),
          FilledButton(onPressed: () => context.read<PeopleCubit>().load(), child: const Text('Retry'))]))),
      PeopleLoaded() => RefreshIndicator(onRefresh: context.read<PeopleCubit>().refresh,
        child: ListView.builder(physics: const AlwaysScrollableScrollPhysics(),
          itemCount: state.people.length + 2, itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Meet someone new', style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6), const Text('Pull down for a fresh collection of people.'),
                if (state.people.isEmpty) const Padding(padding: EdgeInsets.only(top: 20), child: Text('No people found. Try other nationalities.')),
              ]));
            }
            if (index <= state.people.length) return PersonTile(person: state.people[index - 1]);
            return Padding(padding: const EdgeInsets.all(24), child: Column(children: [
              if (state.error != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(state.error!)),
              if (state.loadingMore) const CircularProgressIndicator()
              else OutlinedButton(onPressed: context.read<PeopleCubit>().loadMore,
                child: Text('Load more (${state.people.length} shown)')),
            ]));
          })),
    }));
}
