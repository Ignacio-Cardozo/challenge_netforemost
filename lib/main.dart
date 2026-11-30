import 'package:challenge_netforemost/core/network/dio_client.dart';
import 'package:challenge_netforemost/core/theme/app_theme.dart';
import 'package:challenge_netforemost/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:challenge_netforemost/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/pages/weather_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Composes the dependency graph and starts the app.
void main() {
  final repository = WeatherRepositoryImpl(
    remoteDataSource: WeatherRemoteDataSourceImpl(DioClient()),
  );
  runApp(WeatherApp(repository: repository));
}

/// Root widget: applies the theme, exposes the [WeatherRepository] and
/// provides the app-wide [SavedCitiesBloc].
///
/// Screen-scoped `WeatherBloc`s (city search, city details) are created by
/// the routes that need them from the provided repository.
class WeatherApp extends StatelessWidget {
  /// Creates the app backed by [repository] (injectable for tests).
  const WeatherApp({required this.repository, super.key});

  /// Source of weather data shared by every bloc.
  final WeatherRepository repository;

  @override
  Widget build(BuildContext context) {
    return RepositoryProvider<WeatherRepository>.value(
      value: repository,
      child: BlocProvider(
        create: (_) => SavedCitiesBloc(repository: repository),
        child: MaterialApp(
          title: 'WeatherForemost',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const WeatherPage(),
        ),
      ),
    );
  }
}
