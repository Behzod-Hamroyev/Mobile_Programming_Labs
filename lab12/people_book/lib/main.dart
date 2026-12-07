import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubit/favourites_cubit.dart';
import 'cubit/people_cubit.dart';
import 'cubit/settings_cubit.dart';
import 'data/favourites_db.dart';
import 'data/people_api.dart';
import 'data/settings_store.dart';
import 'screens/people_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final favourites = await FavouritesDb.open();
  runApp(PeopleBookApp(settings: SettingsStore(prefs), favourites: favourites));
}

class PeopleBookApp extends StatelessWidget {
  const PeopleBookApp({
    super.key,
    required this.settings,
    required this.favourites,
  });

  final SettingsStore settings;
  final FavouritesDb favourites;

  @override
  Widget build(BuildContext context) => MultiRepositoryProvider(
    providers: [
      RepositoryProvider(create: (_) => PeopleApi()),
      RepositoryProvider.value(value: settings),
      RepositoryProvider.value(value: favourites),
    ],
    child: MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) => SettingsCubit(context.read<SettingsStore>()),
        ),
        BlocProvider(
          create: (context) =>
              FavouritesCubit(context.read<FavouritesDb>())..load(),
        ),
        BlocProvider(
          create: (context) => PeopleCubit(
            context.read<PeopleApi>(),
            context.read<SettingsStore>(),
          )..load(),
        ),
      ],
      child: BlocListener<SettingsCubit, Settings>(
        listenWhen: (previous, current) =>
            previous.pageSize != current.pageSize ||
            !listEquals(previous.nationalities, current.nationalities),
        listener: (context, _) => context.read<PeopleCubit>().load(),
        child: BlocBuilder<SettingsCubit, Settings>(
          buildWhen: (previous, current) =>
              previous.darkMode != current.darkMode,
          builder: (context, settings) => MaterialApp(
            title: 'People Book',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(colorSchemeSeed: Colors.teal),
            darkTheme: ThemeData(
              colorSchemeSeed: Colors.teal,
              brightness: Brightness.dark,
            ),
            themeMode: settings.darkMode ? ThemeMode.dark : ThemeMode.light,
            home: const PeopleScreen(),
          ),
        ),
      ),
    ),
  );
}
