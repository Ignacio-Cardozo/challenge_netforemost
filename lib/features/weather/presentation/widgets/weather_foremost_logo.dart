import 'package:challenge_netforemost/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// "WeatherForemost" brand mark shown in the black app bar, rendered from
/// the vectors exported from the Figma file.
class WeatherForemostLogo extends StatelessWidget {
  /// Creates the brand logo.
  const WeatherForemostLogo({super.key});

  /// Sun-and-cloud icon asset (38 x 33 dp).
  static const String iconAsset = 'assets/images/logo_icon.svg';

  /// "WeatherForemost" wordmark asset (139 x 13 dp, white).
  static const String wordmarkAsset = 'assets/images/logo_wordmark.svg';

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'WeatherForemost',
      header: true,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(iconAsset, width: 38, height: 33),
            const SizedBox(width: AppSpacing.xxs),
            SvgPicture.asset(wordmarkAsset, width: 139, height: 13),
          ],
        ),
      ),
    );
  }
}
