import 'package:flutter/material.dart';

class FeatureFlag extends StatelessWidget {
  const FeatureFlag({
    super.key,
    required this.enabled,
    required this.enabledChild,
    this.disabledChild,
  });

  final bool enabled;
  final Widget enabledChild;
  final Widget? disabledChild;

  @override
  Widget build(BuildContext context) {
    if (enabled) return enabledChild;
    return disabledChild ?? const SizedBox.shrink();
  }
}
