import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/person.dart';
import '../cubit/favourites_cubit.dart';
import '../screens/details_screen.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({super.key, required this.url, this.size = 48});
  final String url;
  final double size;
  @override
  Widget build(BuildContext context) => ClipOval(child: Image.network(url,
    width: size, height: size, fit: BoxFit.cover,
    errorBuilder: (_, error, stack) => Container(width: size, height: size,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(Icons.person_outline, size: size / 2))));
}
class FavouriteButton extends StatelessWidget {
  const FavouriteButton({super.key, required this.person});
  final Person person;
  @override
  Widget build(BuildContext context) => BlocBuilder<FavouritesCubit, FavouritesState>(
    builder: (context, state) {
      final starred = state is FavouritesLoaded && state.uuids.contains(person.uuid);
      return IconButton(tooltip: starred ? 'Remove favourite' : 'Save favourite',
        onPressed: state is FavouritesLoaded ? () => context.read<FavouritesCubit>().toggle(person) : null,
        icon: Icon(starred ? Icons.star_rounded : Icons.star_border_rounded),
        color: starred ? Colors.amber.shade700 : null);
    });
}
class PersonTile extends StatelessWidget {
  const PersonTile({super.key, required this.person});
  final Person person;
  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
    leading: PersonAvatar(url: person.thumbnail),
    title: Text(person.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
    subtitle: Text('${person.city}, ${person.country} · ${person.nat}'),
    trailing: FavouriteButton(person: person),
    onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DetailsScreen(person: person))));
}
