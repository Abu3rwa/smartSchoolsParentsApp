import 'package:flutter/material.dart';

class SchoolLogoBadge extends StatelessWidget {
  const SchoolLogoBadge({
    super.key,
    required this.logoUrl,
    this.size = 30,
    this.iconSize = 18,
  });

  final String? logoUrl;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final url = (logoUrl ?? '').trim();
    print('SchoolLogoBadge: logoUrl="$logoUrl", resolvedUrl="$url"');
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isEmpty
          ? _fallbackIcon()
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => _fallbackIcon(),
            ),
    );
  }

  Widget _fallbackIcon() {
    return Icon(Icons.school_rounded, color: Colors.white, size: iconSize);
  }
}
