import 'package:flutter/material.dart';
import 'package:nova_store/core/constants/app_assets.dart';

class NovaLoadingWidget extends StatefulWidget {
  final double height;
  final double? width;
  final bool useBadge;

  const NovaLoadingWidget({
    super.key,
    this.height = 24,
    this.width,
    this.useBadge = true,
  });

  @override
  State<NovaLoadingWidget> createState() => _NovaLoadingWidgetState();
}

class _NovaLoadingWidgetState extends State<NovaLoadingWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacityAnimation;
  late final Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);

    _opacityAnimation = Tween<double>(begin: 0.45, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.94, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget logo = Image.asset(
      AppAssets.novaLogoBanner,
      height: widget.height,
      width: widget.width,
      fit: BoxFit.contain,
    );

    if (widget.useBadge) {
      logo = Container(
        padding: EdgeInsets.symmetric(
          horizontal: widget.height * 0.45,
          vertical: widget.height * 0.22,
        ),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(widget.height * 0.35),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: logo,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _opacityAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          ),
        );
      },
      child: logo,
    );
  }
}
