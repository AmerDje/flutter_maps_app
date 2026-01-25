part of 'locale_bloc.dart';

class LocaleState extends Equatable {
  const LocaleState({
    this.locale = const Locale('en'),
  });

  factory LocaleState.initial() => const LocaleState();

  final Locale locale;

  LocaleState copyWith({
    Locale? locale,
  }) {
    return LocaleState(
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object?> get props => [locale];
}
