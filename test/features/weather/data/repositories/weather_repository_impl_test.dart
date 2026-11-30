import 'package:challenge_netforemost/core/error/exceptions.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/utils/app_logger.dart';
import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/data/datasources/weather_remote_datasource.dart';
import 'package:challenge_netforemost/features/weather/data/models/current_weather_model.dart';
import 'package:challenge_netforemost/features/weather/data/models/daily_forecast_model.dart';
import 'package:challenge_netforemost/features/weather/data/models/location_model.dart';
import 'package:challenge_netforemost/features/weather/data/repositories/weather_repository_impl.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/current_weather_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/daily_forecast_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/recording_log_sink.dart';

class MockWeatherRemoteDataSource extends Mock
    implements WeatherRemoteDataSource {}

void main() {
  late MockWeatherRemoteDataSource dataSource;
  late WeatherRepositoryImpl repository;
  late RecordingLogSink logSink;

  const locationKey = '107487';

  const locationModel = LocationModel(
    key: locationKey,
    name: 'Bogotá',
    country: 'Colombia',
    administrativeArea: 'Bogotá D.C.',
  );
  const currentModel = CurrentWeatherModel(
    weatherText: 'Partly sunny',
    weatherIcon: 3,
    isDayTime: true,
    hasPrecipitation: false,
    temperatureCelsius: 17.8,
  );
  final forecastModel = DailyForecastModel(
    date: DateTime(2026, 11, 30),
    minTemperatureCelsius: 9.4,
    maxTemperatureCelsius: 19.6,
    dayIcon: 12,
    dayPhrase: 'Showers',
    nightIcon: 38,
    nightPhrase: 'Mostly cloudy',
  );

  setUp(() {
    dataSource = MockWeatherRemoteDataSource();
    logSink = RecordingLogSink();
    repository = WeatherRepositoryImpl(
      remoteDataSource: dataSource,
      logger: AppLogger(enabled: true, sink: logSink.call),
    );
  });

  /// Every data-layer exception paired with the failure it must map to.
  const exceptionToFailure = <AppException, Failure>{
    BadRequestException(): BadRequestFailure(),
    UnauthorizedException(): InvalidApiKeyFailure(),
    UnauthorizedException('Forbidden', 403): InvalidApiKeyFailure(),
    NotFoundException(): LocationNotFoundFailure(),
    ServerException(): ServerFailure(),
    ServerException('Quota exceeded', 503): ServerFailure(),
    RequestTimeoutException(): TimeoutFailure(),
    NetworkException(): NetworkFailure(),
    ParsingException(): ParsingFailure(),
    UnexpectedException(): UnexpectedFailure(),
  };

  group('searchLocations', () {
    test('returns domain entities on success', () async {
      when(() => dataSource.searchLocations('Bogota'))
          .thenAnswer((_) async => [locationModel]);

      final result = await repository.searchLocations('Bogota');

      expect(
        result,
        const Success<List<LocationEntity>>([
          LocationEntity(
            key: locationKey,
            name: 'Bogotá',
            country: 'Colombia',
            administrativeArea: 'Bogotá D.C.',
          ),
        ]),
      );
    });

    test('trims the query before calling the data source', () async {
      when(() => dataSource.searchLocations('Bogota'))
          .thenAnswer((_) async => []);

      await repository.searchLocations('  Bogota  ');

      verify(() => dataSource.searchLocations('Bogota')).called(1);
    });

    test('returns an empty list without calling the API for a blank '
        'query', () async {
      final result = await repository.searchLocations('   ');

      expect(result, const Success(<LocationEntity>[]));
      verifyZeroInteractions(dataSource);
    });

    for (final MapEntry(key: exception, value: failure)
        in exceptionToFailure.entries) {
      test('maps $exception to ${failure.runtimeType}', () async {
        when(() => dataSource.searchLocations(any())).thenThrow(exception);

        final result = await repository.searchLocations('Bogota');

        expect(result, Failed<List<LocationEntity>>(failure));
      });
    }
  });

  group('getCurrentConditions', () {
    test('returns a domain entity on success', () async {
      when(() => dataSource.getCurrentConditions(locationKey))
          .thenAnswer((_) async => currentModel);

      final result = await repository.getCurrentConditions(locationKey);

      final entity = (result as Success<CurrentWeatherEntity>).data;
      expect(entity.runtimeType, CurrentWeatherEntity);
      expect(entity.props, currentModel.props);
    });

    for (final MapEntry(key: exception, value: failure)
        in exceptionToFailure.entries) {
      test('maps $exception to ${failure.runtimeType}', () async {
        when(() => dataSource.getCurrentConditions(any())).thenThrow(exception);

        final result = await repository.getCurrentConditions(locationKey);

        expect(result, Failed<CurrentWeatherEntity>(failure));
      });
    }

    test('maps non-typed errors to UnexpectedFailure', () async {
      when(() => dataSource.getCurrentConditions(any()))
          .thenThrow(StateError('boom'));

      final result = await repository.getCurrentConditions(locationKey);

      expect(result, const Failed<CurrentWeatherEntity>(UnexpectedFailure()));
    });
  });

  group('error logging', () {
    test('logs the technical details that the Failure hides', () async {
      const exception = UnauthorizedException(
        'Invalid API key. Api Authorization failed',
      );
      when(() => dataSource.getCurrentConditions(any())).thenThrow(exception);

      await repository.getCurrentConditions(locationKey);

      final entry = logSink.entries.single;
      expect(entry.name, WeatherRepositoryImpl.logName);
      expect(entry.level, AppLogger.errorLevel);
      expect(entry.message, contains('getCurrentConditions($locationKey)'));
      expect(entry.message, contains('HTTP 401'));
      expect(entry.message, contains('Api Authorization failed'));
      expect(entry.error, exception);
      expect(entry.stackTrace, isNotNull);
    });

    test('logs unexpected non-typed errors', () async {
      when(() => dataSource.getDailyForecast(any()))
          .thenThrow(StateError('boom'));

      await repository.getDailyForecast(locationKey);

      expect(logSink.entries.single.message, contains('boom'));
      expect(logSink.entries.single.error, isA<StateError>());
    });

    test('logs nothing on success', () async {
      when(() => dataSource.searchLocations('Bogota'))
          .thenAnswer((_) async => [locationModel]);

      await repository.searchLocations('Bogota');

      expect(logSink.entries, isEmpty);
    });
  });

  group('getDailyForecast', () {
    test('returns domain entities on success', () async {
      when(() => dataSource.getDailyForecast(locationKey))
          .thenAnswer((_) async => [forecastModel]);

      final result = await repository.getDailyForecast(locationKey);

      final entities = (result as Success<List<DailyForecastEntity>>).data;
      expect(entities, hasLength(1));
      expect(entities.single.runtimeType, DailyForecastEntity);
      expect(entities.single.props, forecastModel.props);
    });

    for (final MapEntry(key: exception, value: failure)
        in exceptionToFailure.entries) {
      test('maps $exception to ${failure.runtimeType}', () async {
        when(() => dataSource.getDailyForecast(any())).thenThrow(exception);

        final result = await repository.getDailyForecast(locationKey);

        expect(result, Failed<List<DailyForecastEntity>>(failure));
      });
    }
  });

  group('Result.fold', () {
    test('dispatches to the matching branch', () {
      const success = Success<int>(1);
      const failed = Failed<int>(NetworkFailure());

      String describe(Result<int> result) => result.fold(
        onSuccess: (data) => 'data:$data',
        onFailure: (failure) => 'failure:${failure.runtimeType}',
      );

      expect(describe(success), 'data:1');
      expect(describe(failed), 'failure:NetworkFailure');
      expect(success.isSuccess, isTrue);
      expect(failed.isSuccess, isFalse);
    });
  });
}
