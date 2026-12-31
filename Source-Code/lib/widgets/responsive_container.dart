import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Centers and constrains screen content on tablets and wide web viewports
/// while preserving comfortable padding on mobile screens.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppDesign.maxContentWidth,
    this.padding = const EdgeInsets.symmetric(
      horizontal: AppDesign.spaceMd,
      vertical: AppDesign.spaceMd,
    ),
  });

  final Widget child;
  final double maxWidth;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}
