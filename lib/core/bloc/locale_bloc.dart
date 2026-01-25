import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_maps_app/core/client/preferences.dart';

part 'locale_event.dart';
part 'locale_state.dart';

class LocaleBloc extends Bloc<LocaleEvent, LocaleState> {
  LocaleBloc({required this.preferences}) : super(LocaleState.initial()) {
    on<InitLocaleEvent>(_onInitLocale);
    on<ChangeLocaleEvent>(_onChangeLocale);
  }

  final Preferences preferences;

  void _onInitLocale(InitLocaleEvent event, Emitter<LocaleState> emit) {
    final locale = preferences.getLocale();
    if (locale != null) emit(state.copyWith(locale: Locale(locale)));
  }

  Future<void> _onChangeLocale(
    ChangeLocaleEvent event,
    Emitter<LocaleState> emit,
  ) async {
    await preferences.saveLocale(event.locale);
    emit(state.copyWith(locale: Locale(event.locale)));
  }
}
