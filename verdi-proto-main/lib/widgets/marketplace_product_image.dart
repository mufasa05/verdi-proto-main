import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Resolves legacy/dead Unsplash URLs and ensures JPEG format on Flutter Web
/// so CanvasKit never renders opaque black textures or 404 broken icons.
String resolveMarketplaceImageUrl(
  String rawUrl, {
  String? productName,
  String? category,
}) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty) {
    return _defaultImageForProduct(productName: productName, category: category);
  }
  if (trimmed.startsWith('data:image') || trimmed.startsWith('assets/')) {
    return trimmed;
  }

  // Remap known photo IDs & crop listings to crisp local bundled assets
  // so Flutter Web CanvasKit renders them instantaneously with zero CORS/network failures.
  if (trimmed.contains('photo-1592417817098')) {
    if ((productName ?? '').toLowerCase().contains('fungicide') ||
        (category ?? '').toLowerCase() == 'more') {
      return 'assets/images/compound_d.jpg';
    }
    return 'assets/images/tomato.jpg';
  }
  if (trimmed.contains('photo-1551754655')) return 'assets/images/maize.jpg';
  if (trimmed.contains('photo-1518977676601')) return 'assets/images/potatoes.jpg';
  if (trimmed.contains('photo-1618512496248')) return 'assets/images/onion.jpg';
  if (trimmed.contains('photo-1567375698348')) return 'assets/images/green_beans.jpg';
  if (trimmed.contains('photo-1598170845058-12ef4a457939') ||
      trimmed.contains('photo-1594282486552')) {
    return 'assets/images/cabbage.jpg';
  }
  if (trimmed.contains('photo-1523049673857')) return 'assets/images/avocados.jpg';
  if (trimmed.contains('photo-1611080626919')) return 'assets/images/oranges.jpg';
  if (trimmed.contains('photo-1447175008436') ||
      trimmed.contains('photo-1598170845058-32b9d6a5da37')) {
    return 'assets/images/carrots.jpg';
  }
  if (trimmed.contains('photo-1596040033229')) return 'assets/images/sweet_potatoes.jpg';
  if (trimmed.contains('photo-1587049352846')) return 'assets/images/watermelon.jpg';
  if (trimmed.contains('photo-1599599810694')) return 'assets/images/soybeans.jpg';
  if (trimmed.contains('photo-1574323347407')) return 'assets/images/wheat.jpg';
  if (trimmed.contains('photo-1540148426945')) return 'assets/images/garlic.jpg';
  if (trimmed.contains('photo-1563565375')) return 'assets/images/green_peppers.jpg';
  if (trimmed.contains('photo-1567427017947')) return 'assets/images/groundnuts.jpg';
  if (trimmed.contains('photo-1569288052389') ||
      trimmed.contains('photo-1582722872445')) {
    return 'assets/images/eggs.jpg';
  }
  if (trimmed.contains('photo-1571771894821')) return 'assets/images/bananas.jpg';
  if (trimmed.contains('photo-1581092335397')) {
    return 'assets/images/tractor.jpg';
  }
  if (trimmed.contains('photo-1588252303782')) {
    return 'https://images.unsplash.com/photo-1583119022894-919a68a3d0e3?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1615485290177')) {
    return 'https://images.unsplash.com/photo-1615485290382-441e4d049cb5?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1534531141161')) {
    return 'https://images.unsplash.com/photo-1590502593747-42a996133562?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1536511135885')) {
    return 'https://images.unsplash.com/photo-1517282009859-f000ec3b26fe?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1509358271058')) {
    return 'https://images.unsplash.com/photo-1596560548464-f010549b84d7?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1508061257972')) {
    return 'https://images.unsplash.com/photo-1599599810694-b5b37304c041?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1569288052389')) {
    return 'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?fm=jpg&fit=crop&w=900&q=80';
  }
  if (trimmed.contains('photo-1509391365360')) {
    return 'https://images.unsplash.com/photo-1509391366360-2e959784a276?fm=jpg&fit=crop&w=900&q=80';
  }

  // Ensure standard JPEG output instead of WebP/AVIF on Unsplash CDN
  if (trimmed.contains('images.unsplash.com') && trimmed.contains('auto=format')) {
    return trimmed.replaceAll('auto=format', 'fm=jpg');
  }
  return trimmed;
}

String _defaultImageForProduct({String? productName, String? category}) {
  final n = (productName ?? '').toLowerCase();
  final c = (category ?? '').toLowerCase();
  if (n.contains('onion') || c.contains('onion')) return 'assets/images/onion.jpg';
  if (n.contains('tomato') || c.contains('tomato')) return 'assets/images/tomato.jpg';
  if (n.contains('tractor') || n.contains('thresher') || n.contains('mill')) {
    return 'assets/images/tractor.jpg';
  }
  if (n.contains('planter')) return 'assets/images/planter.jpg';
  if (n.contains('fertilizer') || n.contains('compound') || c == 'more') {
    return 'assets/images/compound_d.jpg';
  }
  return 'assets/images/tomato.jpg';
}

/// Consistent, cross-platform produce & input image renderer with offline fallback
/// and guaranteed zero-black-rectangle rendering on Flutter Web CanvasKit.
class VerdiProductImage extends StatelessWidget {
  final String imageUrl;
  final String? productName;
  final String? category;
  final double? width;
  final double? height;
  final BoxFit fit;

  const VerdiProductImage({
    super.key,
    required this.imageUrl,
    this.productName,
    this.category,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    final resolved = resolveMarketplaceImageUrl(
      imageUrl,
      productName: productName,
      category: category,
    );

    Widget child;
    if (resolved.startsWith('data:image')) {
      try {
        final bytes = base64Decode(resolved.split(',').last);
        child = Image.memory(
          bytes,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (_, __, ___) => _StyledProduceFallback(
            productName: productName,
            category: category,
            width: width,
            height: height,
          ),
        );
      } catch (_) {
        child = _StyledProduceFallback(
          productName: productName,
          category: category,
          width: width,
          height: height,
        );
      }
    } else if (resolved.startsWith('assets/')) {
      child = Image.asset(
        resolved,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _StyledProduceFallback(
          productName: productName,
          category: category,
          width: width,
          height: height,
        ),
      );
    } else {
      child = Image.network(
        resolved,
        width: width,
        height: height,
        fit: fit,
        loadingBuilder: (context, imageWidget, loadingProgress) {
          if (loadingProgress == null) return imageWidget;
          return Container(
            width: width,
            height: height,
            color: const Color(0xFFF1F5F9),
            alignment: Alignment.center,
            child: const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF16A34A),
              ),
            ),
          );
        },
        errorBuilder: (_, __, ___) => _StyledProduceFallback(
          productName: productName,
          category: category,
          width: width,
          height: height,
        ),
      );
    }

    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF1F5F9),
      child: child,
    );
  }
}

class _StyledProduceFallback extends StatelessWidget {
  final String? productName;
  final String? category;
  final double? width;
  final double? height;

  const _StyledProduceFallback({
    this.productName,
    this.category,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final text = '${productName ?? ''} ${category ?? ''}'.toLowerCase();
    IconData icon = Icons.eco_rounded;
    List<Color> colors = const [Color(0xFFECFDF5), Color(0xFFD1FAE5)];
    Color accent = const Color(0xFF15803D);

    if (text.contains('maize') || text.contains('grain') || text.contains('wheat') || text.contains('sorghum') || text.contains('millet')) {
      icon = Icons.grass_rounded;
      colors = const [Color(0xFFFEF9C3), Color(0xFFFEF08A)];
      accent = const Color(0xFFA16207);
    } else if (text.contains('tractor') || text.contains('plough') || text.contains('planter') || text.contains('pump') || text.contains('thresher') || text.contains('mill')) {
      icon = Icons.agriculture_rounded;
      colors = const [Color(0xFFEFF6FF), Color(0xFFDBEAFE)];
      accent = const Color(0xFF1D4ED8);
    } else if (text.contains('bull') || text.contains('goat') || text.contains('sheep') || text.contains('chicken') || text.contains('egg') || text.contains('milk') || text.contains('hen')) {
      icon = Icons.pets_rounded;
      colors = const [Color(0xFFFFF7ED), Color(0xFFFFEDD5)];
      accent = const Color(0xFFC2410C);
    } else if (text.contains('fruit') || text.contains('orange') || text.contains('avocado') || text.contains('apple') || text.contains('banana') || text.contains('lemon') || text.contains('grape')) {
      icon = Icons.local_florist_rounded;
      colors = const [Color(0xFFFFF1F2), Color(0xFFFFE4E6)];
      accent = const Color(0xFFBE123C);
    }

    final isCompact = (width != null && width! <= 80) || (height != null && height! <= 80);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(8),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: accent, size: isCompact ? 26 : 36),
          if (!isCompact && (productName ?? '').isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              productName!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
