import 'package:flutter/material.dart';
import 'package:nova_store/core/constants/app_assets.dart';

class NovaLogo extends StatelessWidget {
  const NovaLogo({
    super.key,
    required this.height,
  });

  static const String heroTag = 'nova_logo';
  static const double aspectRatio = 745 / 95;

  /// Matches the pre-12 Android and iOS launch screen logo (34dp x 267dp / 34pt x 267pt).
  /// Android 12+ clips its splash icon to a 192dp circle, so launch_logo_v31 uses
  /// the maximum unclipped size (24dp x 188dp) centered on the same background.
  static const double splashHeight = 34;
  static const double headerHeight = 22;
  static const Curve heroCurve = Curves.easeInOutCubic;

  final double height;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;

    return Hero(
      tag: heroTag,
      curve: heroCurve,
      createRectTween: (begin, end) => RectTween(begin: begin, end: end),
      flightShuttleBuilder: (
        flightContext,
        animation,
        flightDirection,
        fromHeroContext,
        toHeroContext,
      ) {
        final fromColor = Theme.of(fromHeroContext).colorScheme.onSurface;
        final toColor = Theme.of(toHeroContext).colorScheme.onSurface;
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            return Image.asset(
              AppAssets.novaLogoBannerTransparent,
              fit: BoxFit.contain,
              color: Color.lerp(fromColor, toColor, animation.value),
              gaplessPlayback: true,
              filterQuality: FilterQuality.high,
            );
          },
        );
      },
      child: SizedBox(
        width: height * aspectRatio,
        height: height,
        child: Image.asset(
          AppAssets.novaLogoBannerTransparent,
          fit: BoxFit.contain,
          color: color,
          gaplessPlayback: true,
          filterQuality: FilterQuality.high,
        ),
      ),
    );
  }
}
