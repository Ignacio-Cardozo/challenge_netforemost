import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Single-color SVG icon that behaves like an [Icon]: by default it takes
/// its [color] and [size] from the ambient [IconTheme], so it adapts to
/// `IconButton`, `FloatingActionButton` and selected/disabled states.
class SvgIcon extends StatelessWidget {
  /// Creates an icon from the SVG [asset], e.g. one of `AppIcons`.
  const SvgIcon(this.asset, {this.size, this.color, super.key});

  /// Path of the SVG asset to draw.
  final String asset;

  /// Width and height in logical pixels; defaults to [IconTheme] size.
  final double? size;

  /// Fill color; defaults to [IconTheme] color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 24;
    final effectiveColor = color ?? iconTheme.color ?? Colors.black;

    return SvgPicture.asset(
      asset,
      width: effectiveSize,
      height: effectiveSize,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}
