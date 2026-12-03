import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/favourites_cubit.dart';
import '../models/person.dart';
import '../widgets/person_tile.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.person});
  final Person person;
  Future<void> _editNote(BuildContext context, String? note) async {
    final cubit = context.read<FavouritesCubit>();
    final value = await showDialog<String>(context: context,
      builder: (_) => _NoteDialog(note: note));
    if (value != null && !cubit.isClosed) await cubit.updateNote(person.uuid, value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Person details'), actions: [FavouriteButton(person: person)]),
    body: ListView(padding: const EdgeInsets.all(24), children: [
      Center(child: PersonAvatar(url: person.picture, size: 144)), const SizedBox(height: 20),
      Text(person.fullName, textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineMedium),
      Text('${person.nat} · ${person.age} years old', textAlign: TextAlign.center), const SizedBox(height: 24),
      _row(Icons.email_outlined, 'Email', person.email),
      _row(Icons.phone_outlined, 'Phone', person.phone),
      _row(Icons.location_on_outlined, 'Address', '${person.city}, ${person.country}, ${person.postcode}'),
      _row(Icons.cake_outlined, 'Birthday', '${person.birthday.toIso8601String().split('T').first} · age ${person.age}'),
      _row(Icons.explore_outlined, 'Coordinates', '${person.latitude}, ${person.longitude}'),
      _row(Icons.badge_outlined, 'ID', person.idValue ?? 'Not provided'),
      const Divider(height: 32),
      BlocBuilder<FavouritesCubit, FavouritesState>(builder: (context, state) {
        if (state is! FavouritesLoaded || !state.uuids.contains(person.uuid)) {
          return const Text('Save this person as a favourite to add a personal note.');
        }
        final note = state.notes[person.uuid];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Your note', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8), Text(note == null || note.isEmpty ? 'No note yet.' : note),
          TextButton.icon(onPressed: () => _editNote(context, note),
            icon: const Icon(Icons.edit_outlined), label: const Text('Edit note')),
        ]);
      }),
    ]));
  Widget _row(IconData icon, String label, String value) => ListTile(
    contentPadding: EdgeInsets.zero, leading: Icon(icon), title: Text(label), subtitle: SelectableText(value));
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog({this.note});
  final String? note;
  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}
class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _controller = TextEditingController(text: widget.note);
  @override
  void dispose() { _controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Personal note'),
    content: TextField(controller: _controller, autofocus: true, maxLines: 4, maxLength: 500,
      decoration: const InputDecoration(hintText: 'Something to remember…')),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
      FilledButton(onPressed: () => Navigator.pop(context, _controller.text.trim()), child: const Text('Save')),
    ]);
}
