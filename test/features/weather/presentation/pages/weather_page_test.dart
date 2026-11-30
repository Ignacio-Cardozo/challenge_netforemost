import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/utils/result.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/pages/weather_detail_page.dart';
import 'package:challenge_netforemost/features/weather/presentation/pages/weather_page.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/add_city_sheet.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/current_weather_card.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/saved_city_card.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_test_data.dart';

void main() {
  late MockSavedCitiesBloc savedCitiesBloc;
  late MockWeatherRepository repository;

  setUpAll(registerBlocFallbackValues);

  setUp(() {
    savedCitiesBloc = MockSavedCitiesBloc();
    repository = MockWeatherRepository();
  });

  Future<void> pumpPage(
    WidgetTester tester, {
    SavedCitiesState state = const SavedCitiesState(),
    Stream<SavedCitiesState>? stream,
  }) async {
    whenListen(
      savedCitiesBloc,
      stream ?? const Stream<SavedCitiesState>.empty(),
      initialState: state,
    );
    await tester.pumpApp(
      const WeatherPage(),
      repository: repository,
      savedCitiesBloc: savedCitiesBloc,
    );
  }

  /// Finds the SVG picture loaded from [assetName].
  Finder findSvgAsset(String assetName) => find.byWidgetPredicate(
    (widget) =>
        widget is SvgPicture &&
        widget.bytesLoader is SvgAssetLoader &&
        (widget.bytesLoader as SvgAssetLoader).assetName == assetName,
  );

  final savedCities = SavedCitiesState(
    cities: [
      SavedCity(
        location: WeatherTestData.miami,
        description: 'This is my favorite city.',
        currentWeather: WeatherTestData.sunny,
      ),
      const SavedCity(location: WeatherTestData.minnesota, isLoading: true),
    ],
  );

  group('empty state', () {
    testWidgets('shows the illustration and the add-a-city prompt', (
      tester,
    ) async {
      await pumpPage(tester);
      await tester.pumpSvgs();

      expect(find.byType(NoCitiesView), findsOneWidget);
      expect(findSvgAsset('assets/images/no_data.svg'), findsOneWidget);
      expect(find.text('No data Found'), findsOneWidget);
      expect(
        find.text('Please add a city to track its weather'),
        findsOneWidget,
      );
      expect(find.byType(SavedCityCard), findsNothing);
      expect(tester.takeException(), isNull);
    });

    testWidgets('renders the brand logo from its SVG assets', (tester) async {
      await pumpPage(tester);
      await tester.pumpSvgs();

      expect(findSvgAsset('assets/images/logo_icon.svg'), findsOneWidget);
      expect(findSvgAsset('assets/images/logo_wordmark.svg'), findsOneWidget);
      expect(find.bySemanticsLabel('WeatherForemost'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('saved cities list', () {
    testWidgets('renders one card per city in a lazy list', (tester) async {
      await pumpPage(tester, state: savedCities);

      expect(find.byType(ListView), findsOneWidget);
      expect(find.byType(SavedCityCard), findsNWidgets(2));
      expect(find.byType(NoCitiesView), findsNothing);
    });

    testWidgets('shows name, description and weather summary', (tester) async {
      await pumpPage(tester, state: savedCities);

      expect(find.text('Miami'), findsOneWidget);
      expect(find.text('This is my favorite city.'), findsOneWidget);
      expect(find.text('11:00 AM'), findsOneWidget);
      expect(find.byIcon(Icons.wb_sunny), findsOneWidget);
    });

    testWidgets('shows a progress indicator for a city still loading', (
      tester,
    ) async {
      await pumpPage(tester, state: savedCities);

      final minnesotaCard = find.ancestor(
        of: find.text('Minnesota'),
        matching: find.byType(SavedCityCard),
      );
      expect(
        find.descendant(
          of: minnesotaCard,
          matching: find.byType(CircularProgressIndicator),
        ),
        findsOneWidget,
      );
    });

    testWidgets('shows an error icon for a city whose weather failed', (
      tester,
    ) async {
      await pumpPage(
        tester,
        state: const SavedCitiesState(
          cities: [
            SavedCity(
              location: WeatherTestData.miami,
              failure: NetworkFailure(),
            ),
          ],
        ),
      );

      expect(find.byIcon(Icons.cloud_off), findsOneWidget);
      expect(find.text('--'), findsOneWidget);
    });

    testWidgets('pull-to-refresh dispatches SavedCitiesRefreshed', (
      tester,
    ) async {
      final states = StreamController<SavedCitiesState>();
      addTearDown(states.close);
      // No city is loading, so no spinner keeps the test from settling.
      final loaded = SavedCitiesState(
        cities: [
          SavedCity(
            location: WeatherTestData.miami,
            currentWeather: WeatherTestData.sunny,
          ),
        ],
      );
      await pumpPage(tester, state: loaded, stream: states.stream);

      await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      verify(() => savedCitiesBloc.add(const SavedCitiesRefreshed())).called(1);

      // Finish the refresh so the indicator goes away.
      states.add(loaded);
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });
  });

  group('navigation', () {
    testWidgets('tapping the add button opens the Add City sheet', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      expect(find.byType(AddCitySheet), findsOneWidget);
      expect(find.text('Add City'), findsOneWidget);
      expect(find.text('Save City'), findsOneWidget);
    });

    testWidgets('tapping a city card opens its weather details', (
      tester,
    ) async {
      when(() => repository.getCurrentConditions(WeatherTestData.miami.key))
          .thenAnswer((_) async => Success(WeatherTestData.sunny));
      when(() => repository.getDailyForecast(WeatherTestData.miami.key))
          .thenAnswer((_) async => Success(WeatherTestData.forecast));
      await pumpPage(tester, state: savedCities);

      await tester.tap(find.text('Miami'));
      await tester.pumpAndSettle();

      expect(find.byType(WeatherDetailPage), findsOneWidget);
      expect(find.byType(CurrentWeatherCard), findsOneWidget);
      verify(() => repository.getCurrentConditions(WeatherTestData.miami.key))
          .called(1);
    });
  });

  group('bottom navigation', () {
    List<IconButton> navigationButtons(WidgetTester tester) => tester
        .widgetList<IconButton>(find.byType(IconButton))
        .where((button) => button.iconSize == 32)
        .toList();

    testWidgets('Home is the active tab and the others are locked', (
      tester,
    ) async {
      await pumpPage(tester);

      final buttons = navigationButtons(tester);
      expect(buttons, hasLength(3));
      expect(buttons.map((button) => button.isSelected), [true, false, false]);
      expect(buttons.map((button) => button.onPressed != null), [
        true,
        false,
        false,
      ]);
    });

    testWidgets('tapping a locked tab keeps the saved cities screen', (
      tester,
    ) async {
      await pumpPage(tester);

      await tester.tap(find.byTooltip('Profile (coming soon)'));
      await tester.pumpAndSettle();

      expect(find.byType(NoCitiesView), findsOneWidget);
    });
  });
}
