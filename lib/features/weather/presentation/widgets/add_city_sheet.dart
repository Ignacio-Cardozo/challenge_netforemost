import 'dart:async';

import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_icons.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:challenge_netforemost/core/theme/app_theme.dart';
import 'package:challenge_netforemost/core/theme/app_typography.dart';
import 'package:challenge_netforemost/features/weather/domain/entities/location_entity.dart';
import 'package:challenge_netforemost/features/weather/domain/repositories/weather_repository.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/saved_cities_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/bloc/weather_bloc.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/location_search_list.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/svg_icon.dart';
import 'package:challenge_netforemost/features/weather/presentation/widgets/weather_feedback_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Figma "Add City" bottom sheet: city autocomplete, optional description
/// and a "Save City" button enabled once a city is chosen.
///
/// Searches through its own [WeatherBloc] and saves through the
/// [SavedCitiesBloc] found above it.
class AddCitySheet extends StatefulWidget {
  /// Creates the sheet content.
  const AddCitySheet({
    this.debounceDuration = const Duration(milliseconds: 400),
    super.key,
  });

  /// Delay after the last keystroke before a search is dispatched.
  final Duration debounceDuration;

  /// Opens the sheet as a modal bottom sheet above [context].
  ///
  /// Requires a [WeatherRepository] and a [SavedCitiesBloc] in the tree.
  static Future<void> show(BuildContext context) {
    final repository = context.read<WeatherRepository>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: AppSpacing.maxContentWidth),
      builder: (_) => BlocProvider(
        create: (_) => WeatherBloc(repository: repository),
        child: const AddCitySheet(),
      ),
    );
  }

  @override
  State<AddCitySheet> createState() => _AddCitySheetState();
}

class _AddCitySheetState extends State<AddCitySheet> {
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _descriptionFocus = FocusNode();
  Timer? _debounce;
  LocationEntity? _selected;

  @override
  void dispose() {
    _debounce?.cancel();
    _cityController.dispose();
    _descriptionController.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _onCityChanged(String text) {
    // Editing the text invalidates a previously chosen city.
    if (_selected != null) setState(() => _selected = null);
    _debounce?.cancel();
    _debounce = Timer(widget.debounceDuration, () => _search(text));
  }

  void _search(String text) {
    _debounce?.cancel();
    if (!mounted) return;
    context.read<WeatherBloc>().add(SearchLocationsRequested(text));
  }

  void _clearCity() {
    _cityController.clear();
    setState(() => _selected = null);
    _search('');
  }

  void _selectCity(LocationEntity location) {
    _debounce?.cancel();
    _cityController.value = TextEditingValue(
      text: location.name,
      selection: TextSelection.collapsed(offset: location.name.length),
    );
    setState(() => _selected = location);
    _descriptionFocus.requestFocus();
  }

  void _save() {
    final location = _selected;
    if (location == null) return;
    context.read<SavedCitiesBloc>().add(
      SavedCityAdded(
        location: location,
        description: _descriptionController.text,
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final descriptionHeight = MediaQuery.textScalerOf(context)
        .scale(AppSpacing.descriptionFieldHeight);

    // Scrollable so short screens, landscape or large text sizes never
    // overflow when the keyboard is open.
    return SingleChildScrollView(
      // Lift the content above the on-screen keyboard.
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SheetHeader(),
          // Fixed minimum height, as in the design, so the button does not
          // jump when the suggestions menu opens or closes.
          ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.addCitySheetBodyMinHeight,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xxl),
                ValueListenableBuilder<TextEditingValue>(
                  valueListenable: _cityController,
                  builder: (context, value, _) => TextField(
                    controller: _cityController,
                    autofocus: true,
                    onChanged: _onCityChanged,
                    onSubmitted: _search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: 'Add City',
                      // The design draws this label in Roboto.
                      floatingLabelStyle: WidgetStateTextStyle.resolveWith(
                        (states) => AppTheme.floatingLabelStyle(
                          states,
                          fontFamily: AppTypography.labelFontFamily,
                        ),
                      ),
                      suffixIcon: value.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear city',
                              icon: const SvgIcon(AppIcons.cancel),
                              onPressed: _clearCity,
                            ),
                    ),
                  ),
                ),
                if (_selected == null)
                  _Suggestions(onSelected: _selectCity)
                else ...[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    height: descriptionHeight,
                    child: TextField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocus,
                      expands: true,
                      minLines: null,
                      maxLines: null,
                      textAlignVertical: TextAlignVertical.top,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Add a description',
                      ),
                    ),
                  ),
                ],
                // With the minimum body height this leaves 16 dp under the
                // menu and keeps the button at the bottom, as in the design.
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
          FilledButton(
            onPressed: _selected == null ? null : _save,
            child: const Text('Save City'),
          ),
        ],
      ),
    );
  }
}

/// 36 dp sheet header with the 32 x 4 dp drag handle, as in the design.
class _SheetHeader extends StatelessWidget {
  const _SheetHeader();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 36,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.outline,
            borderRadius: BorderRadius.all(Radius.circular(100)),
          ),
          child: SizedBox(width: 32, height: 4),
        ),
      ),
    );
  }
}

/// Search feedback below the city field: progress, suggestions, empty
/// results or an inline error with retry.
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onSelected});

  final ValueChanged<LocationEntity> onSelected;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<WeatherBloc>().state;
    final Widget content = switch (state) {
      LocationSearchLoading() => const _SuggestionsCard(
        child: _SearchingIndicator(),
      ),
      LocationSearchLoaded(:final query, :final locations) => _SuggestionsCard(
        child: LocationSearchList(
          query: query,
          locations: locations,
          onSelected: onSelected,
        ),
      ),
      LocationSearchEmpty(:final query) => LocationSearchList(
        query: query,
        locations: const [],
        onSelected: (_) {},
      ),
      LocationSearchFailure(:final query, :final failure) => _InlineError(
        message: failure.message,
        icon: WeatherErrorView.iconFor(failure),
        onRetry: () =>
            context.read<WeatherBloc>().add(SearchLocationsRequested(query)),
      ),
      _ => const SizedBox.shrink(),
    };

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topCenter,
      child: content,
    );
  }
}

/// Elevated menu below the city field, matching the Figma "Menu":
/// 4 dp corners, 8 dp vertical padding and a two-layer shadow.
class _SuggestionsCard extends StatelessWidget {
  const _SuggestionsCard({required this.child});

  /// Height of four 48 dp rows plus padding; more results scroll.
  static const double maxHeight = 4 * AppSpacing.menuItemHeight + 16;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.all(Radius.circular(AppSpacing.radiusSm)),
        boxShadow: [
          BoxShadow(
            color: Color(0x26000000),
            offset: Offset(0, 2),
            blurRadius: 6,
            spreadRadius: 2,
          ),
          BoxShadow(
            color: Color(0x4D000000),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(
          Radius.circular(AppSpacing.radiusSm),
        ),
        child: Material(
          color: AppColors.surface,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.textScalerOf(context).scale(maxHeight),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Circular progress indicator shown in the suggestions menu while the
/// AccuWeather location search is in progress.
class _SearchingIndicator extends StatelessWidget {
  const _SearchingIndicator();

  /// Height of the loading area: two suggestion rows.
  static const double height = 2 * AppSpacing.menuItemHeight;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Center(
        child: Semantics(
          label: 'Searching cities',
          liveRegion: true,
          child: const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      ),
    );
  }
}

/// Compact error row shown when the city search fails.
class _InlineError extends StatelessWidget {
  const _InlineError({
    required this.message,
    required this.icon,
    required this.onRetry,
  });

  final String message;
  final IconData icon;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: [
          Icon(icon, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: AppColors.error),
            ),
          ),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
