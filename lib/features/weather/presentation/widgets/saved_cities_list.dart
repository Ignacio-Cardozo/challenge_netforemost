import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/saved_city_card.dart';
import 'package:flutter/material.dart';

/// Lazily built list of the user's [cities], one [SavedCityCard] each.
///
/// Always scrollable so it can sit inside a `RefreshIndicator`.
class SavedCitiesList extends StatelessWidget {
  /// Creates the list; [onCityTap] receives the tapped location.
  const SavedCitiesList({
    required this.cities,
    required this.onCityTap,
    super.key,
  });

  /// Saved cities to display, in insertion order.
  final List<SavedCity> cities;

  /// Called with the location of the tapped card.
  final ValueChanged<LocationEntity> onCityTap;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      // Bottom padding keeps the last card clear of the FAB.
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xxl,
        AppSpacing.lg,
        96,
      ),
      itemCount: cities.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.lg),
      itemBuilder: (context, index) {
        final city = cities[index];
        return SavedCityCard(city: city, onTap: () => onCityTap(city.location));
      },
    );
  }
}
