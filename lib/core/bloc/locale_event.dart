part of 'locale_bloc.dart';

abstract class LocaleEvent extends Equatable {
  const LocaleEvent();

  @override
  List<Object?> get props => [];
}

class InitLocaleEvent extends LocaleEvent {
  const InitLocaleEvent();
}

class ChangeLocaleEvent extends LocaleEvent {
  const ChangeLocaleEvent(this.locale);

  final String locale;

  @override
  List<Object?> get props => [locale];
}
