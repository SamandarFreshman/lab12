import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/settings_cubit.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Settings')),
    body: BlocBuilder<SettingsCubit, Settings>(builder: (context, settings) {
      final cubit = context.read<SettingsCubit>();
      return AbsorbPointer(absorbing: settings.saving, child: ListView(padding: const EdgeInsets.all(20), children: [
        Text('Make it yours', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Dark mode'),
          subtitle: const Text('Remembered when you reopen the app'),
          value: settings.darkMode, onChanged: cubit.setDarkMode),
        const Divider(height: 32), Text('People per page', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 12), SegmentedButton<int>(
          segments: [for (final size in [10, 20, 50]) ButtonSegment(value: size, label: Text('$size'))],
          selected: {settings.pageSize}, onSelectionChanged: (value) => cubit.setPageSize(value.first)),
        const SizedBox(height: 28), Text('Nationalities', style: Theme.of(context).textTheme.titleMedium),
        const Text('Select none to include every nationality.'), const SizedBox(height: 12),
        Wrap(spacing: 8, children: [for (final nat in ['us', 'gb', 'fr', 'nl', 'de', 'dk', 'es', 'au'])
          FilterChip(label: Text(nat.toUpperCase()), selected: settings.nationalities.contains(nat), onSelected: (selected) {
            final nats = [...settings.nationalities];
            selected ? nats.add(nat) : nats.remove(nat);
            cubit.setNationalities(nats);
          })]),
        const SizedBox(height: 28), OutlinedButton.icon(onPressed: cubit.reset,
          icon: const Icon(Icons.restart_alt), label: const Text('Reset settings')),
        const Text('Resets the theme, page size, nationalities and seed. Your favourites stay saved.'),
        if (settings.saving) const LinearProgressIndicator(),
        if (settings.error != null) Padding(padding: const EdgeInsets.only(top: 16), child: Text(settings.error!)),
      ]));
    }));
}
