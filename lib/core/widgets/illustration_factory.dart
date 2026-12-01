import 'package:material_ui/material_ui.dart';
import '../theme/nacar_tokens.dart';

/// Factory interface for rendering service illustrations and stylist avatars.
/// `PhotoFactory` replaces `SvgIllustrationFactory` with the exact same interface
/// without touching any screen (Section 8).
abstract interface class IllustrationFactory {
  Widget serviceIllustration(
    String assetOrKey, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  });

  Widget stylistAvatar(
    String assetOrKey, {
    double size = 50,
  });
}

class PhotoFactory implements IllustrationFactory {
  const PhotoFactory();

  static String resolveServiceAssetPath(String key) {
    var clean = key;
    if (clean.startsWith('assets/services/')) {
      clean = clean.substring('assets/services/'.length);
    }
    if (clean.startsWith('a-')) {
      clean = clean.substring(2);
    }
    if (clean.endsWith('.svg') ||
        clean.endsWith('.jpg') ||
        clean.endsWith('.png')) {
      clean = clean.substring(0, clean.length - 4);
    }
    switch (clean) {
      case 'mani':
        return 'assets/services/manicure.jpg';
      case 'pedi':
        return 'assets/services/pedicure.jpg';
      default:
        return 'assets/services/$clean.jpg';
    }
  }

  static String resolveStylistPhotoPath(String key) {
    var clean = key;
    if (clean.startsWith('assets/stylists/')) {
      clean = clean.substring('assets/stylists/'.length);
    }
    if (clean.endsWith('.svg')) {
      clean = clean.substring(0, clean.length - 4);
    } else if (clean.endsWith('.jpg') || clean.endsWith('.png')) {
      return 'assets/stylists/$clean';
    }
    return 'assets/stylists/$clean.jpg';
  }

  @override
  Widget serviceIllustration(
    String assetOrKey, {
    BoxFit fit = BoxFit.cover,
    double? width,
    double? height,
  }) {
    final path = resolveServiceAssetPath(assetOrKey);
    return Image.asset(
      path,
      fit: BoxFit.cover,
      alignment: const Alignment(0.0, -0.16),
      width: width,
      height: height,
    );
  }

  @override
  Widget stylistAvatar(
    String assetOrKey, {
    double size = 50,
  }) {
    final path = resolveStylistPhotoPath(assetOrKey);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: NacarTokens.light.chip,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.cover,
        alignment: Alignment.center,
      ),
    );
  }
}

class SvgIllustrationFactory extends PhotoFactory {
  const SvgIllustrationFactory();
}
