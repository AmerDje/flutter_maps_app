import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'package:flutter_maps_app/core/bloc/locale_bloc.dart';
import 'package:flutter_maps_app/core/bloc/settings_bloc.dart';
import 'package:flutter_maps_app/core/client/cached_maps_client.dart';
import 'package:flutter_maps_app/core/client/i_maps_client.dart';
import 'package:flutter_maps_app/core/client/maps_client.dart';
import 'package:flutter_maps_app/core/client/preferences.dart';
import 'package:flutter_maps_app/features/home/presentation/view/map_view.dart';
import 'package:flutter_maps_app/l10n/app_localizations.dart';
import 'package:http/http.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MapsApp extends StatelessWidget {
  const MapsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (_, snapshot) {
        if (!snapshot.hasData) {
          return const MaterialApp(
            home: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return MultiRepositoryProvider(
          providers: [
            RepositoryProvider(create: (_) => Client()),
            RepositoryProvider(
              create: (_) => Preferences(preferences: snapshot.data!),
            ),
            RepositoryProvider<IMapsClient>(
              create: (context) => CachedMapsClient(
                client: MapsClient(client: context.read<Client>()),
              ),
            ),
          ],
          child: MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) => SettingsBloc(
                  preferences: context.read<Preferences>(),
                ),
              ),
              BlocProvider(
                create: (context) => LocaleBloc(
                  preferences: context.read<Preferences>(),
                )..add(const InitLocaleEvent()),
              ),
            ],
            child: BlocBuilder<LocaleBloc, LocaleState>(
              buildWhen: (previous, current) =>
                  previous.locale != current.locale,
              builder: (context, state) {
                return MaterialApp(
                  theme: ThemeData(primarySwatch: Colors.blue),
                  locale: state.locale,
                  localizationsDelegates: const [
                    AppLocalizations.delegate,
                    GlobalMaterialLocalizations.delegate,
                    GlobalWidgetsLocalizations.delegate,
                    GlobalCupertinoLocalizations.delegate,
                  ],
                  supportedLocales: const [
                    Locale('en'),
                    Locale('es'),
                  ],
                  onGenerateTitle: (context) =>
                      AppLocalizations.of(context)!.appTitle,
                  home: const MapPage(),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
