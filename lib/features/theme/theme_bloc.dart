import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'theme_event.dart';
import 'theme_state.dart';

class ThemeBloc extends Bloc<ThemeEvent, ThemeState> {
  ThemeBloc() : super(ThemeState(ThemeMode.light, true)) {
    on<ToggleThemeEvent>((event, emit) {
      if (state.themeMode == ThemeMode.light) {
        emit(ThemeState(ThemeMode.dark, state.isEnglish));
      } else {
        emit(ThemeState(ThemeMode.light, state.isEnglish));
      }
    });

    on<ToggleLanguageEvent>((event, emit) {
      if (state.isEnglish == true) {
        emit(ThemeState(state.themeMode, false));
      } else {
        emit(ThemeState(state.themeMode, true));
      }
    });
  }
}
