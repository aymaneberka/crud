import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/local/prefs_service.dart';

class SettingsState extends Equatable {
  final ThemeMode themeMode;
  final bool syncEnabled;
  final bool loading;
  final String? error;

  const SettingsState({
    required this.themeMode,
    required this.syncEnabled,
    this.loading = false,
    this.error,
  });

  factory SettingsState.initial() =>
      const SettingsState(themeMode: ThemeMode.system, syncEnabled: true);

  SettingsState copyWith({
    ThemeMode? themeMode,
    bool? syncEnabled,
    bool? loading,
    String? error,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      syncEnabled: syncEnabled ?? this.syncEnabled,
      loading: loading ?? this.loading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [themeMode, syncEnabled, loading, error];
}

class SettingsCubit extends Cubit<SettingsState> {
  final PrefsService prefs;

  SettingsCubit(this.prefs) : super(SettingsState.initial());

  void loadSettings() {
    emit(
      state.copyWith(
        themeMode: prefs.getThemeMode(),
        syncEnabled: prefs.getSyncEnabled(),
      ),
    );
  }

  Future<void> toggleTheme([ThemeMode? mode]) async {
    final nextMode =
        mode ??
        (state.themeMode == ThemeMode.light
            ? ThemeMode.dark
            : state.themeMode == ThemeMode.dark
            ? ThemeMode.system
            : ThemeMode.light);
    await prefs.setThemeMode(nextMode);
    emit(state.copyWith(themeMode: nextMode));
  }

  Future<void> toggleSync() async {
    final enabled = !state.syncEnabled;
    await prefs.setSyncEnabled(enabled);
    emit(state.copyWith(syncEnabled: enabled));
  }
}
