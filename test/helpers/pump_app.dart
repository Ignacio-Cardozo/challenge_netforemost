import 'package:challenge_netforemost/core/theme/app_theme.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

/// Widget-test helpers shared by the presentation tests.
extension PumpApp on WidgetTester {
  /// Pumps [home] inside a themed [MaterialApp] on a 360 x 800 dp screen
  /// (the Figma frame size), above the given optional dependencies.
  Future<void> pumpApp(
    Widget home, {
    WeatherRepository? repository,
    SavedCitiesBloc? savedCitiesBloc,
    WeatherBloc? weatherBloc,
  }) async {
    view
      ..physicalSize = const Size(360, 800)
      ..devicePixelRatio = 1;
    addTearDown(view.reset);

    Widget app = MaterialApp(theme: AppTheme.light, home: home);
    if (weatherBloc != null) {
      app = BlocProvider<WeatherBloc>.value(value: weatherBloc, child: app);
    }
    if (savedCitiesBloc != null) {
      app = BlocProvider<SavedCitiesBloc>.value(
        value: savedCitiesBloc,
        child: app,
      );
    }
    if (repository != null) {
      app = RepositoryProvider<WeatherRepository>.value(
        value: repository,
        child: app,
      );
    }
    await pumpWidget(app);
  }

  /// Lets `flutter_svg` decode its assets (it works outside the fake test
  /// clock) and rebuilds, so SVG-related errors surface in the test.
  Future<void> pumpSvgs() async {
    await runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await pump();
  }
}
