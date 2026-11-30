import 'package:challenge_netforemost/core/error/failures.dart';
import 'package:challenge_netforemost/core/theme/app_colors.dart';
import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Figma "Home - No city" empty state, shown while no city is saved.
class NoCitiesView extends StatelessWidget {
  /// Creates the empty state.
  const NoCitiesView({super.key});

  @override
  Widget build(BuildContext context) {
    return const _FeedbackLayout(
      illustration: _NoDataIllustration(),
      title: 'No data Found',
      message: 'Please add a city to track its weather',
    );
  }
}

/// Centered progress indicator with an optional [message].
class WeatherLoadingView extends StatelessWidget {
  /// Creates a loading view showing [message] below the spinner.
  const WeatherLoadingView({this.message, super.key});

  /// Optional text describing what is being loaded.
  final String? message;

  @override
  Widget build(BuildContext context) {
    final text = message;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          if (text != null) ...[
            const SizedBox(height: AppSpacing.lg),
            Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}

/// Error view describing [failure] with a tailored icon and title, plus a
/// retry button when [onRetry] is provided.
class WeatherErrorView extends StatelessWidget {
  /// Creates an error view for [failure].
  const WeatherErrorView({required this.failure, this.onRetry, super.key});

  /// Typed failure whose user-friendly message is displayed.
  final Failure failure;

  /// Called when the user taps "Retry"; hides the button when `null`.
  final VoidCallback? onRetry;

  /// Icon that best represents [failure].
  static IconData iconFor(Failure failure) => switch (failure) {
    NetworkFailure() => Icons.wifi_off,
    TimeoutFailure() => Icons.timer_off_outlined,
    BadRequestFailure() => Icons.search_off,
    InvalidApiKeyFailure() => Icons.key_off_outlined,
    LocationNotFoundFailure() => Icons.location_off_outlined,
    ServerFailure() => Icons.cloud_off,
    ParsingFailure() => Icons.report_problem_outlined,
    UnexpectedFailure() => Icons.error_outline,
  };

  /// Short title that summarizes [failure].
  static String titleFor(Failure failure) => switch (failure) {
    NetworkFailure() => 'No connection',
    TimeoutFailure() => 'Request timed out',
    BadRequestFailure() => 'Invalid request',
    InvalidApiKeyFailure() => 'Invalid API key',
    LocationNotFoundFailure() => 'Location not found',
    ServerFailure() => 'Service unavailable',
    ParsingFailure() => 'Unexpected data',
    UnexpectedFailure() => 'Something went wrong',
  };

  @override
  Widget build(BuildContext context) {
    final retry = onRetry;
    return _FeedbackLayout(
      illustration: Icon(iconFor(failure), size: 64, color: AppColors.error),
      title: titleFor(failure),
      message: failure.message,
      action: retry == null
          ? null
          : FilledButton.icon(
              onPressed: retry,
              style: FilledButton.styleFrom(
                minimumSize: const Size(160, AppSpacing.buttonHeight),
              ),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
    );
  }
}

/// Shared centered layout for feedback views: illustration, title, message
/// and an optional action.
class _FeedbackLayout extends StatelessWidget {
  const _FeedbackLayout({
    required this.illustration,
    required this.title,
    required this.message,
    this.action,
  });

  final Widget illustration;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final actionWidget = action;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            illustration,
            const SizedBox(height: AppSpacing.lg),
            Text(
              title,
              style: textTheme.titleMedium?.copyWith(
                color: AppColors.textMuted,
                letterSpacing: 0,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              message,
              style: textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            if (actionWidget != null) ...[
              const SizedBox(height: AppSpacing.xl),
              actionWidget,
            ],
          ],
        ),
      ),
    );
  }
}

/// Sun-and-cloud with a magnifier exported from the Figma empty state
/// (106 x 107 dp).
class _NoDataIllustration extends StatelessWidget {
  const _NoDataIllustration();

  /// Illustration asset exported from the design.
  static const String asset = 'assets/images/no_data.svg';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: 106,
      height: 107,
      excludeFromSemantics: true,
    );
  }
}
