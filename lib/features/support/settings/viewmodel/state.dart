part of 'cubit.dart';

class SettingsState extends Equatable {
  final AppSettings settings;
  final BlocState<AppSettings> fetch;
  final BlocState<void> update;

  const SettingsState({
    required this.settings,
    required this.fetch,
    required this.update,
  });

  SettingsState.def()
      : settings = const AppSettings(),
        fetch = BlocState<AppSettings>(),
        update = BlocState<void>();

  SettingsState copyWith({
    AppSettings? settings,
    BlocState<AppSettings>? fetch,
    BlocState<void>? update,
  }) {
    return SettingsState(
      settings: settings ?? this.settings,
      fetch: fetch ?? this.fetch,
      update: update ?? this.update,
    );
  }

  @override
  List<Object?> get props => [settings, fetch, update];
}
