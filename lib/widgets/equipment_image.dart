import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// Displays an equipment image from a base64 data URI, network URL, or asset path,
/// falling back cleanly to [fallbackIcon].
class EquipmentImage extends StatelessWidget {
  final String image;
  final IconData fallbackIcon;
  final BoxFit fit;
  final double iconSize;
  final int? cacheWidth;

  const EquipmentImage({
    super.key,
    required this.image,
    required this.fallbackIcon,
    this.fit = BoxFit.cover,
    this.iconSize = 54,
    this.cacheWidth,
  });

  Uint8List? _tryDecodeDataUri(String value) {
    final commaIndex = value.indexOf(',');
    if (commaIndex == -1 || commaIndex >= value.length - 1) return null;
    try {
      return base64Decode(value.substring(commaIndex + 1));
    } catch (_) {
      return null;
    }
  }

  Widget _placeholder() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE3ECF8), Color(0xFFCFDDF0)],
        ),
      ),
      child: Center(
        child: Icon(fallbackIcon, size: iconSize, color: AppTheme.court),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final src = image.trim();
    if (src.isEmpty) return _placeholder();

    if (src.startsWith('data:image/')) {
      final bytes = _tryDecodeDataUri(src);
      if (bytes == null) return _placeholder();
      return Image.memory(
        bytes,
        fit: fit,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    if (src.startsWith('http://') || src.startsWith('https://')) {
      return Image.network(
        src,
        fit: fit,
        cacheWidth: cacheWidth,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return Image.asset(
      src,
      fit: fit,
      cacheWidth: cacheWidth,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }
}
