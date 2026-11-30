import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_icons.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/pages/weather_detail_page.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/add_city_sheet.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/saved_cities_list.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/svg_icon.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_foremost_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Main screen from the Figma "Home" frames: black branded app bar, the
/// saved cities list with its "+" button, and the bottom navigation bar
/// with "Home" as the active tab.
///
/// Expects a [SavedCitiesBloc] above it in the widget tree.
class WeatherPage extends StatelessWidget {
  /// Creates the main screen.
  const WeatherPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const WeatherForemostLogo()),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppSpacing.maxContentWidth,
          ),
          child: const _SavedCitiesTab(),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.fabExtraBottomMargin),
        child: FloatingActionButton(
          tooltip: 'Add city',
          onPressed: () => AddCitySheet.show(context),
          child: const SvgIcon(AppIcons.add),
        ),
      ),
      bottomNavigationBar: const _BottomNavigation(),
    );
  }
}

/// Figma bottom bar: white, 64 dp tall, grey top border and three 32 dp
/// outlined icons.
///
/// "Home" is the active tab (blue). "Cities" and "Profile" have no screens
/// yet, so they are locked: disabled, grey and announced as unavailable.
class _BottomNavigation extends StatelessWidget {
  const _BottomNavigation();

  /// Width of the design frame the icon positions are taken from.
  static const double designWidth = 360;

  /// Side padding that centers the icons at x = 88, 180 and 272 dp with
  /// 48 dp touch targets (72 dp in the design, minus the 8 dp of extra
  /// touch area on each side).
  static const double horizontalPadding = 64;

  static const List<({String icon, String label, bool enabled})> _items = [
    (icon: AppIcons.navHome, label: 'Home', enabled: true),
    (icon: AppIcons.navLocation, label: 'Cities (coming soon)', enabled: false),
    (icon: AppIcons.navPerson, label: 'Profile (coming soon)', enabled: false),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.textMuted)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSpacing.navigationBarHeight,
          child: Center(
            // Keep the design spacing on wide screens instead of spreading
            // the icons across the whole width.
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: designWidth),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final item in _items)
                      IconButton(
                        tooltip: item.label,
                        isSelected: item.enabled,
                        iconSize: AppSpacing.navigationIconSize,
                        disabledColor: AppColors.textMuted,
                        selectedIcon: SvgIcon(
                          item.icon,
                          color: AppColors.primary,
                        ),
                        icon: SvgIcon(item.icon),
                        // Home is the current screen; the rest are locked.
                        onPressed: item.enabled ? () {} : null,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Saved cities list, or the "No data Found" state when it is empty.
class _SavedCitiesTab extends StatelessWidget {
  const _SavedCitiesTab();

  Future<void> _refresh(SavedCitiesBloc bloc) async {
    bloc.add(const SavedCitiesRefreshed());
    // Completes once the bloc leaves the "refreshing" state.
    await bloc.stream.firstWhere((state) => !state.isRefreshing);
  }

  void _openDetails(BuildContext context, LocationEntity location) {
    Navigator.of(context).push(WeatherDetailPage.route(context, location));
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SavedCitiesBloc, SavedCitiesState>(
      builder: (context, state) {
        if (state.cities.isEmpty) return const NoCitiesView();

        final bloc = context.read<SavedCitiesBloc>();
        return RefreshIndicator(
          onRefresh: () => _refresh(bloc),
          child: SavedCitiesList(
            cities: state.cities,
            onCityTap: (location) => _openDetails(context, location),
          ),
        );
      },
    );
  }
}
