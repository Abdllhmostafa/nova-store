import 'package:flutter/material.dart';
import 'package:nova_store/core/constants/app_assets.dart';

class RouteLogoWidget extends StatelessWidget {
  final double height;
  final bool darkBackground;

  const RouteLogoWidget({
    super.key,
    this.height = 36,
    this.darkBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    if (darkBackground) {
      return Image.asset(
        AppAssets.novaLogoBanner,
        height: height,
        fit: BoxFit.contain,
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Image.asset(
        AppAssets.novaLogoBanner,
        height: height,
        fit: BoxFit.contain,
      ),
    );
  }
}
