import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:mocktail/mocktail.dart';

/// [WeatherBloc] whose states are scripted with `whenListen`.
class MockWeatherBloc extends MockBloc<WeatherEvent, WeatherState>
    implements WeatherBloc {}

/// [SavedCitiesBloc] whose states are scripted with `whenListen`.
class MockSavedCitiesBloc extends MockBloc<SavedCitiesEvent, SavedCitiesState>
    implements SavedCitiesBloc {}

/// Repository mock for flows that create real blocs (routes, sheets).
class MockWeatherRepository extends Mock implements WeatherRepository {}

/// Registers the fallback values needed by `any()` on bloc events.
void registerBlocFallbackValues() {
  registerFallbackValue(const SearchLocationsRequested(''));
  registerFallbackValue(const SavedCitiesRefreshed());
}
