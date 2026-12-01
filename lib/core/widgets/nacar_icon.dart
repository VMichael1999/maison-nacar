import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import '../theme/nacar_tokens.dart';

/// Renders any of the 35 Maison Nácar vector icons (`assets/icons/<name>.svg`)
/// with stroke-width 1.7, or filled for stars/hearts when active.
class NacarIcon extends StatelessWidget {
  const NacarIcon(
    this.name, {
    super.key,
    this.size = 22,
    this.color,
    this.filled = false,
  });

  final String name;
  final double size;
  final Color? color;
  final bool filled;

  static const Map<String, String> _rawPaths = {
    'home':
        '<path d="M4 10.5L12 4l8 6.5V19a1.5 1.5 0 0 1-1.5 1.5H15v-6H9v6H5.5A1.5 1.5 0 0 1 4 19z"/>',
    'spark':
        '<path d="M12 3c.6 4.6 2.4 6.4 7 7c-4.6.6-6.4 2.4-7 7c-.6-4.6-2.4-6.4-7-7c4.6-.6 6.4-2.4 7-7z"/><path d="M19 15.5c.2 1.6.9 2.3 2.5 2.5c-1.6.2-2.3.9-2.5 2.5c-.2-1.6-.9-2.3-2.5-2.5c1.6-.2 2.3-.9 2.5-2.5z"/>',
    'cal':
        '<rect x="4" y="5" width="16" height="15.5" rx="3"/><path d="M8 3v4M16 3v4M4 10h16"/>',
    'calp':
        '<path d="M20 12V8a3 3 0 0 0-3-3H7a3 3 0 0 0-3 3v9.5a3 3 0 0 0 3 3h5M8 3v4M16 3v4M4 10h16M18 15v6M15 18h6"/>',
    'user':
        '<circle cx="12" cy="8" r="4"/><path d="M5 20.5v-1a5 5 0 0 1 5-5h4a5 5 0 0 1 5 5v1"/>',
    'users':
        '<circle cx="9" cy="8" r="3.5"/><path d="M3 20v-1a4.5 4.5 0 0 1 4.5-4.5h3A4.5 4.5 0 0 1 15 19v1M16 4.6a3.5 3.5 0 0 1 0 6.8M18 14.6A4.5 4.5 0 0 1 21 19v1"/>',
    'scissors':
        '<circle cx="6" cy="7" r="2.6"/><circle cx="6" cy="17" r="2.6"/><path d="M8.2 8.4L20 18M8.2 15.6L20 6"/>',
    'check': '<path d="M5 12.5l4.5 4.5L19 7.5"/>',
    'checkc':
        '<circle cx="12" cy="12" r="9"/><path d="M8 12.3l2.8 2.8L16.2 9.6"/>',
    'clock': '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
    'timer':
        '<circle cx="12" cy="13.5" r="7.5"/><path d="M12 9.5v4l2.5 1.5M9.5 3h5M12 3v3"/>',
    'tag':
        '<path d="M3.5 12V4.5h7.5l9.5 9.5l-7.5 7.5z"/><circle cx="7.8" cy="8.8" r="1.4"/>',
    'pin':
        '<path d="M12 21s-7-6.1-7-11.5a7 7 0 0 1 14 0C19 14.9 12 21 12 21z"/><circle cx="12" cy="9.5" r="2.5"/>',
    'nav': '<path d="M3.5 11L20 4l-7 16.5l-2.2-7.3z"/>',
    'phone':
        '<path d="M5 4h4l2 5l-2.5 1.5a11 11 0 0 0 5 5L15 13l5 2v4a2 2 0 0 1-2 2A16 16 0 0 1 3 6a2 2 0 0 1 2-2"/>',
    'chat':
        '<path d="M12 3.5a8.5 8.5 0 0 0-7.4 12.7L3.5 20.5l4.4-1.1A8.5 8.5 0 1 0 12 3.5z"/><path d="M9 10.5h6M9 13.5h4"/>',
    'bell':
        '<path d="M10 5a2 2 0 1 1 4 0a7 7 0 0 1 4 6v3a4 4 0 0 0 2 3H4a4 4 0 0 0 2-3v-3a7 7 0 0 1 4-6M9 17v1a3 3 0 0 0 6 0v-1"/>',
    'search':
        '<circle cx="10.5" cy="10.5" r="6.5"/><path d="M20 20l-4.6-4.6"/>',
    'back': '<path d="M15 6l-6 6l6 6"/>',
    'chev': '<path d="M9 6l6 6l-6 6"/>',
    'down': '<path d="M6 9l6 6l6-6"/>',
    'x': '<path d="M6 6l12 12M18 6L6 18"/>',
    'plus': '<path d="M12 5v14M5 12h14"/>',
    'heart':
        '<path d="M19.5 12.6L12 20l-7.5-7.4A5 5 0 1 1 12 6a5 5 0 1 1 7.5 6.6"/>',
    'star':
        '<path d="M12 2.8l2.8 5.8l6.4.9l-4.6 4.5l1.1 6.3L12 17.3l-5.7 3l1.1-6.3L2.8 9.5l6.4-.9z"/>',
    'lock':
        '<rect x="5" y="11" width="14" height="9.5" rx="2.2"/><path d="M8 11V8a4 4 0 0 1 8 0v3"/>',
    'shield':
        '<path d="M12 3a12 12 0 0 0 8.5 3A12 12 0 0 1 12 21A12 12 0 0 1 3.5 6A12 12 0 0 0 12 3"/><path d="M9 12l2 2l4-4"/>',
    'card':
        '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3 10h18M7 15h3"/>',
    'mail':
        '<rect x="3" y="5.5" width="18" height="13" rx="2.5"/><path d="M3.5 7l8.5 6l8.5-6"/>',
    'eye':
        '<path d="M2.5 12S6 5.5 12 5.5S21.5 12 21.5 12S18 18.5 12 18.5S2.5 12 2.5 12z"/><circle cx="12" cy="12" r="3"/>',
    'eyeoff':
        '<path d="M3 3l18 18M10.6 6c.5-.1.9-.1 1.4-.1c6 0 9.5 6.5 9.5 6.5a17 17 0 0 1-2.8 3.5M6.6 6.7C4 8.4 2.5 12 2.5 12S6 18.5 12 18.5c1.8 0 3.3-.5 4.6-1.3M9.9 9.9a3 3 0 0 0 4.2 4.2"/>',
    'repeat':
        '<path d="M4 11V9a3 3 0 0 1 3-3h12M16 3l3 3l-3 3M20 13v2a3 3 0 0 1-3 3H5M8 21l-3-3l3-3"/>',
    'edit':
        '<path d="M4 20h4L19 9a2.8 2.8 0 0 0-4-4L4 16z"/><path d="M13.5 6.5l4 4"/>',
    'note':
        '<path d="M6 3.5h9l4 4V19a1.5 1.5 0 0 1-1.5 1.5h-11A1.5 1.5 0 0 1 5 19V5a1.5 1.5 0 0 1 1-1.5z"/><path d="M14.5 3.5V8H19M8.5 12h7M8.5 15.5h5"/>',
    'info': '<circle cx="12" cy="12" r="9"/><path d="M12 11v5.5M12 7.6v.1"/>',
    'help':
        '<circle cx="12" cy="12" r="9"/><path d="M9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .9-1 1.6v.6M12 17.2v.1"/>',
    'logout':
        '<path d="M14 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h6a2 2 0 0 0 2-2v-2M9 12h12M18 9l3 3l-3 3"/>',
    'store':
        '<path d="M4 10v10.5h16V10M3 7l2-3.5h14L21 7a3 3 0 0 1-6 0a3 3 0 0 1-6 0a3 3 0 0 1-6 0M10 20.5v-5h4v5"/>',
    'cancel': '<circle cx="12" cy="12" r="9"/><path d="M9 9l6 6M15 9l-6 6"/>',
    'gift':
        '<rect x="3.5" y="8" width="17" height="4" rx="1"/><path d="M5 12v8.5h14V12M12 8v12.5M12 8C9 8 7.5 4 9.5 3.5S12 8 12 8zM12 8c3 0 4.5-4 2.5-4.5S12 8 12 8z"/>',
    'wait':
        '<path d="M7 3.5h10M7 20.5h10M8 3.5c0 4 8 4.5 8 8.5s-8 4.5-8 8.5M16 3.5c0 2.5-2 3.6-4 4.8"/>',
    'sun':
        '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2M12 19.5v2M2.5 12h2M19.5 12h2M5.3 5.3l1.4 1.4M17.3 17.3l1.4 1.4M5.3 18.7l1.4-1.4M17.3 6.7l1.4-1.4"/>',
    'sunset':
        '<path d="M5 17a7 7 0 0 1 14 0M2.5 17h19M12 3.5v4M9.5 6L12 3.5L14.5 6M4.6 10.6l1.4 1.4M19.4 10.6L18 12M6 20.5h12"/>',
    'moon': '<path d="M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z"/>',
    'trash':
        '<path d="M4 7h16M10 11v6M14 11v6M5 7l1 12a2 2 0 0 0 2 2h8a2 2 0 0 0 2-2l1-12M9 7V4h6v3"/>',
    'wifi':
        '<path d="M2.5 9a14 14 0 0 1 19 0M5.5 12.5a9.5 9.5 0 0 1 13 0M8.6 16a5 5 0 0 1 6.8 0M12 19.5v.1M3 3l18 18"/>',
    'arrow_right': '<path d="M5 12h14M13 6l6 6l-6 6"/>',
  };

  @override
  Widget build(BuildContext context) {
    final cleanName = name.startsWith('i-') ? name.substring(2) : name;
    final effectiveColor =
        color ?? IconTheme.of(context).color ?? context.tokens.ink;
    final hex =
        '#${(effectiveColor.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
    final inner = _rawPaths[cleanName] ?? _rawPaths['spark']!;
    final fillAttr = filled ? hex : 'none';
    final strokeAttr =
        filled && cleanName == 'star' ? 'none' : hex;
    final svgString =
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="$fillAttr" stroke="$strokeAttr" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round">$inner</svg>';

    return SvgPicture.string(
      svgString,
      width: size,
      height: size,
    );
  }
}
