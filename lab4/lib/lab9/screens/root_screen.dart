import '../l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/settings/settings_cubit.dart';
import '../blocs/settings/settings_state.dart';
import '../data/favorites_store.dart';
import '../theme.dart';
import 'favorites_screen.dart';
import 'feed_screen.dart';
import 'profile_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _currentIndex = 0;
  late final FavoritesStore _favorites = context.read<FavoritesStore>();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          FeedScreen(favorites: _favorites),
          FavoritesScreen(favorites: _favorites),
          BlocBuilder<SettingsCubit, SettingsState>(
            builder: (context, settings) {
              final cubit = context.read<SettingsCubit>();
              return ProfileScreen(
                displayName: settings.displayName,
                isDarkMode: settings.isDarkMode,
                notes: settings.notes,
                onThemeChanged: cubit.updateTheme,
                onDisplayNameSaved: cubit.updateDisplayName,
                onNotesChanged: cubit.updateNotes,
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: _favorites,
        builder: (context, _) => BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: colorScheme.surface,
          selectedItemColor: FlipColors.blue,
          unselectedItemColor: colorScheme.brightness == Brightness.dark
              ? Colors.white60
              : FlipColors.grey,
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home),
              label: context.tr('Главная', 'Home'),
            ),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: _favorites.items.isNotEmpty,
                label: Text('${_favorites.items.length}'),
                backgroundColor: FlipColors.red,
                child: const Icon(Icons.favorite_border),
              ),
              activeIcon: const Icon(Icons.favorite),
              label: context.tr('Избранное', 'Favorites'),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: context.tr('Профиль', 'Profile'),
            ),
          ],
        ),
      ),
    );
  }
}
