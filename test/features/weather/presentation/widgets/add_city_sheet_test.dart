import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/add_city_sheet.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/location_search_list.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/weather_test_data.dart';

void main() {
  const debounce = Duration(milliseconds: 400);

  late MockWeatherBloc weatherBloc;
  late MockSavedCitiesBloc savedCitiesBloc;
  late StreamController<WeatherState> searchStates;

  setUpAll(registerBlocFallbackValues);

  setUp(() {
    weatherBloc = MockWeatherBloc();
    savedCitiesBloc = MockSavedCitiesBloc();
    searchStates = StreamController<WeatherState>();
    whenListen(
      weatherBloc,
      searchStates.stream,
      initialState: const WeatherInitial(),
    );
    whenListen(
      savedCitiesBloc,
      const Stream<SavedCitiesState>.empty(),
      initialState: const SavedCitiesState(),
    );
  });

  tearDown(() => searchStates.close());

  /// Opens the sheet as a real modal bottom sheet backed by the mocks.
  Future<void> openSheet(WidgetTester tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => MultiBlocProvider(
                  providers: [
                    BlocProvider<WeatherBloc>.value(value: weatherBloc),
                    BlocProvider<SavedCitiesBloc>.value(value: savedCitiesBloc),
                  ],
                  child: const AddCitySheet(debounceDuration: debounce),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  /// Emits [state] from the mocked search bloc and rebuilds.
  Future<void> emit(WidgetTester tester, WeatherState state) async {
    searchStates.add(state);
    await tester.pumpAndSettle();
  }

  Finder cityField() => find.byType(TextField).first;

  FilledButton saveButton(WidgetTester tester) =>
      tester.widget<FilledButton>(find.byType(FilledButton));

  Future<void> showResults(WidgetTester tester) async {
    await emit(
      tester,
      const LocationSearchLoaded(
        query: 'Mi',
        locations: [WeatherTestData.miami, WeatherTestData.minnesota],
      ),
    );
  }

  group('debounced search', () {
    testWidgets('dispatches the search only after the debounce delay', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(cityField(), 'Mia');
      await tester.pump(debounce - const Duration(milliseconds: 100));
      verifyNever(() => weatherBloc.add(any()));

      await tester.pump(const Duration(milliseconds: 100));
      verify(() => weatherBloc.add(const SearchLocationsRequested('Mia')))
          .called(1);
    });

    testWidgets('restarts the delay on every keystroke', (tester) async {
      await openSheet(tester);

      await tester.enterText(cityField(), 'M');
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(cityField(), 'Mi');
      await tester.pump(debounce);

      verify(() => weatherBloc.add(const SearchLocationsRequested('Mi')))
          .called(1);
      verifyNever(() => weatherBloc.add(const SearchLocationsRequested('M')));
    });

    testWidgets('searches immediately when the keyboard action is used', (
      tester,
    ) async {
      await openSheet(tester);

      await tester.enterText(cityField(), 'Miami');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      verify(() => weatherBloc.add(const SearchLocationsRequested('Miami')))
          .called(1);
      // The pending debounce was cancelled: no second search.
      await tester.pump(debounce);
      verifyNever(() => weatherBloc.add(any()));
    });

    testWidgets('the clear button empties the field and resets the search', (
      tester,
    ) async {
      await openSheet(tester);
      await tester.enterText(cityField(), 'Mi');
      await tester.pump(debounce);

      await tester.tap(find.byTooltip('Clear city'));
      await tester.pump();

      expect(tester.widget<TextField>(cityField()).controller?.text, isEmpty);
      verify(() => weatherBloc.add(const SearchLocationsRequested('')))
          .called(1);
    });
  });

  group('autocomplete results', () {
    testWidgets('shows a circular indicator while searching', (tester) async {
      await openSheet(tester);

      searchStates.add(const LocationSearchLoading('Mi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.bySemanticsLabel('Searching cities'), findsOneWidget);
    });

    testWidgets('renders the matching cities in a lazy list', (tester) async {
      await openSheet(tester);
      await showResults(tester);

      expect(find.byType(LocationSearchList), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(LocationSearchList),
          matching: find.byType(ListView),
        ),
        findsOneWidget,
      );
      expect(find.textContaining('Miami', findRichText: true), findsOneWidget);
      expect(
        find.textContaining('Minnesota', findRichText: true),
        findsOneWidget,
      );
    });

    testWidgets('shows a message when no city matches', (tester) async {
      await openSheet(tester);

      await emit(tester, const LocationSearchEmpty('Xyz'));

      expect(
        find.text('No cities found for "Xyz". Try another name.'),
        findsOneWidget,
      );
    });

    testWidgets('selecting a city fills the field and shows Description', (
      tester,
    ) async {
      await openSheet(tester);
      await showResults(tester);

      await tester.tap(find.textContaining('Miami', findRichText: true));
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(cityField()).controller?.text, 'Miami');
      expect(find.text('Description'), findsOneWidget);
      expect(find.byType(LocationSearchList), findsNothing);
    });
  });

  group('Save City button', () {
    testWidgets('is disabled until a city is selected', (tester) async {
      await openSheet(tester);
      expect(saveButton(tester).onPressed, isNull);

      await showResults(tester);
      expect(saveButton(tester).onPressed, isNull);

      await tester.tap(find.textContaining('Miami', findRichText: true));
      await tester.pumpAndSettle();
      expect(saveButton(tester).onPressed, isNotNull);
    });

    testWidgets('is disabled again when the selected city is edited', (
      tester,
    ) async {
      await openSheet(tester);
      await showResults(tester);
      await tester.tap(find.textContaining('Miami', findRichText: true));
      await tester.pumpAndSettle();

      await tester.enterText(cityField(), 'Miam');
      await tester.pump(debounce);

      expect(saveButton(tester).onPressed, isNull);
      expect(find.text('Description'), findsNothing);
    });

    testWidgets('saves the city with its description and closes the sheet', (
      tester,
    ) async {
      await openSheet(tester);
      await showResults(tester);
      await tester.tap(find.textContaining('Miami', findRichText: true));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).last, 'Beach trip');
      await tester.tap(find.text('Save City'));
      await tester.pumpAndSettle();

      verify(
        () => savedCitiesBloc.add(
          const SavedCityAdded(
            location: WeatherTestData.miami,
            description: 'Beach trip',
          ),
        ),
      ).called(1);
      expect(find.byType(AddCitySheet), findsNothing);
    });
  });

  group('inline search errors', () {
    const failures = <Failure>[
      InvalidApiKeyFailure(),
      LocationNotFoundFailure(),
      NetworkFailure(),
    ];

    for (final failure in failures) {
      testWidgets('shows ${failure.runtimeType} feedback and retries', (
        tester,
      ) async {
        await openSheet(tester);

        await emit(
          tester,
          LocationSearchFailure(query: 'Mi', failure: failure),
        );

        expect(find.text(failure.message), findsOneWidget);
        expect(find.byIcon(WeatherErrorView.iconFor(failure)), findsOneWidget);

        await tester.tap(find.text('Retry'));
        await tester.pump();

        verify(() => weatherBloc.add(const SearchLocationsRequested('Mi')))
            .called(1);
      });
    }
  });
}
