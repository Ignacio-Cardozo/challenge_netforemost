import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/pages/weather_detail_page.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/current_weather_card.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/daily_forecast_list.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_test_data.dart';

void main() {
  late MockWeatherBloc weatherBloc;

  setUpAll(registerBlocFallbackValues);

  setUp(() => weatherBloc = MockWeatherBloc());

  final loaded = WeatherLoaded(
    location: WeatherTestData.miami,
    currentWeather: WeatherTestData.sunny,
    forecast: WeatherTestData.forecast,
  );

  Future<void> pumpPage(
    WidgetTester tester, {
    required WeatherState state,
    Stream<WeatherState>? stream,
  }) async {
    whenListen(
      weatherBloc,
      stream ?? const Stream<WeatherState>.empty(),
      initialState: state,
    );
    await tester.pumpApp(
      const WeatherDetailPage(location: WeatherTestData.miami),
      weatherBloc: weatherBloc,
    );
  }

  group('loading', () {
    for (final state in const <WeatherState>[
      WeatherInitial(),
      WeatherLoading(WeatherTestData.miami),
    ]) {
      testWidgets('shows a progress indicator on ${state.runtimeType}', (
        tester,
      ) async {
        await pumpPage(tester, state: state);

        expect(find.byType(WeatherLoadingView), findsOneWidget);
        expect(find.byType(CircularProgressIndicator), findsOneWidget);
        expect(find.text('Loading weather...'), findsOneWidget);
        expect(find.byType(CurrentWeatherCard), findsNothing);
      });
    }
  });

  group('loaded weather', () {
    testWidgets('renders the current conditions card', (tester) async {
      await pumpPage(tester, state: loaded);

      expect(find.byType(CurrentWeatherCard), findsOneWidget);
      // City name in the app bar and in the card.
      expect(find.text('Miami'), findsNWidgets(2));
      expect(find.text('Florida, United States'), findsOneWidget);
      expect(find.text('29°'), findsOneWidget);
      expect(find.text('Sunny'), findsWidgets);
      expect(find.text('Updated at 11:00 AM'), findsOneWidget);
      expect(find.text('33°'), findsOneWidget);
      expect(find.text('70%'), findsOneWidget);
      expect(find.text('15 km/h'), findsOneWidget);
    });

    testWidgets('renders the 5-day forecast in a lazy horizontal list', (
      tester,
    ) async {
      await pumpPage(tester, state: loaded);

      expect(find.byType(DailyForecastList), findsOneWidget);
      expect(find.text('5-day forecast'), findsOneWidget);
      final forecastList = find.descendant(
        of: find.byType(DailyForecastList),
        matching: find.byType(ListView),
      );
      expect(forecastList, findsOneWidget);
      expect(
        tester.widget<ListView>(forecastList).scrollDirection,
        Axis.horizontal,
      );
      expect(find.text('Nov 30'), findsOneWidget);
      // The last day is only built once it scrolls into view.
      expect(find.text('Dec 4'), findsNothing);

      await tester.dragUntilVisible(
        find.text('Dec 4'),
        forecastList,
        const Offset(-200, 0),
      );

      expect(find.text('Dec 4'), findsOneWidget);
      expect(find.text('32° / 24°', findRichText: true), findsOneWidget);
    });

    testWidgets('pull-to-refresh dispatches RefreshWeatherRequested', (
      tester,
    ) async {
      final states = StreamController<WeatherState>();
      addTearDown(states.close);
      await pumpPage(tester, state: loaded, stream: states.stream);

      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 400),
        1000,
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => weatherBloc.add(const RefreshWeatherRequested())).called(1);

      // The refresh completes when the bloc leaves the refreshing state.
      states.add(loaded);
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('errors', () {
    const failures = <Failure>[
      BadRequestFailure(),
      InvalidApiKeyFailure(),
      LocationNotFoundFailure(),
      ServerFailure(),
      NetworkFailure(),
      TimeoutFailure(),
    ];

    for (final failure in failures) {
      testWidgets('shows ${failure.runtimeType} feedback and retries', (
        tester,
      ) async {
        await pumpPage(
          tester,
          state: WeatherFailure(
            location: WeatherTestData.miami,
            failure: failure,
          ),
        );

        expect(find.byType(WeatherErrorView), findsOneWidget);
        expect(find.text(WeatherErrorView.titleFor(failure)), findsOneWidget);
        expect(find.text(failure.message), findsOneWidget);
        expect(find.byIcon(WeatherErrorView.iconFor(failure)), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pump();

        verify(
          () => weatherBloc.add(
            const WeatherForLocationRequested(WeatherTestData.miami),
          ),
        ).called(1);
      });
    }
  });
}
