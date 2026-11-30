import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/current_weather_card.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Detail screen for a saved city: current conditions and the 5-day
/// forecast, with pull-to-refresh.
///
/// Expects a [WeatherBloc] above it; use [route] to create one.
class WeatherDetailPage extends StatelessWidget {
  /// Creates the detail screen for [location].
  const WeatherDetailPage({required this.location, super.key});

  /// City whose weather is displayed.
  final LocationEntity location;

  /// Builds a route that provides a fresh [WeatherBloc] already loading
  /// the weather of [location].
  ///
  /// Requires a [WeatherRepository] above [context].
  static Route<void> route(BuildContext context, LocationEntity location) {
    final repository = context.read<WeatherRepository>();
    return MaterialPageRoute<void>(
      builder: (_) => BlocProvider(
        create: (_) =>
            WeatherBloc(repository: repository)
              ..add(WeatherForLocationRequested(location)),
        child: WeatherDetailPage(location: location),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(location.name)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: BlocBuilder<WeatherBloc, WeatherState>(
            builder: (context, state) => switch (state) {
              WeatherLoaded() => _WeatherDetails(state: state),
              WeatherFailure(:final failure) => WeatherErrorView(
                failure: failure,
                onRetry: () => context.read<WeatherBloc>().add(
                  WeatherForLocationRequested(location),
                ),
              ),
              _ => const WeatherLoadingView(message: 'Loading weather...'),
            },
          ),
        ),
      ),
    );
  }
}

/// Current conditions and forecast, with pull-to-refresh.
class _WeatherDetails extends StatelessWidget {
  const _WeatherDetails({required this.state});

  final WeatherLoaded state;

  Future<void> _refresh(WeatherBloc bloc) async {
    bloc.add(const RefreshWeatherRequested());
    // Completes once the bloc leaves the "refreshing" state.
    await bloc.stream.firstWhere(
      (state) => state is! WeatherLoaded || !state.isRefreshing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<WeatherBloc>();
    final textTheme = Theme.of(context).textTheme;

    return RefreshIndicator(
      onRefresh: () => _refresh(bloc),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          CurrentWeatherCard(
            location: state.location,
            currentWeather: state.currentWeather,
          ),
          const SizedBox(height: AppSpacing.xl),
          Text('5-day forecast', style: textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          DailyForecastList(forecast: state.forecast),
        ],
      ),
    );
  }
}
