import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:flutter/material.dart';

/// Lazily built list of city suggestions for the "Add City" field, styled
/// as the Figma menu items (48 dp rows, 12 dp side padding).
///
/// Calls [onSelected] when a row is tapped. When [locations] is empty a
/// short "no results" message for [query] is shown instead.
class LocationSearchList extends StatelessWidget {
  /// Creates the suggestions list for [query].
  const LocationSearchList({
    required this.query,
    required this.locations,
    required this.onSelected,
    super.key,
  });

  /// Query that produced [locations].
  final String query;

  /// Suggested locations, in the order returned by the API.
  final List<LocationEntity> locations;

  /// Called with the location chosen by the user.
  final ValueChanged<LocationEntity> onSelected;

  @override
  Widget build(BuildContext context) {
    if (locations.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
        child: Text(
          'No cities found for "$query". Try another name.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return ListView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: locations.length,
      itemBuilder: (context, index) => _SuggestionTile(
        location: locations[index],
        onTap: () => onSelected(locations[index]),
      ),
    );
  }
}

/// Single suggestion row: city name, followed by its region in a smaller
/// grey text to tell apart homonymous cities.
class _SuggestionTile extends StatelessWidget {
  const _SuggestionTile({required this.location, required this.onTap});

  final LocationEntity location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final region = [
      location.administrativeArea,
      location.country,
    ].where((part) => part.isNotEmpty).join(', ');

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.menuItemHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text.rich(
              TextSpan(
                text: location.name,
                style: textTheme.bodyLarge,
                children: [
                  if (region.isNotEmpty)
                    TextSpan(text: '  $region', style: textTheme.labelSmall),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
