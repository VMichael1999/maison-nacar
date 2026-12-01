abstract final class Validators {
  static bool isValidFullName(String input) {
    final words =
        input.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return words.length >= 2;
  }

  static String digitsOnly(String input) =>
      input.replaceAll(RegExp(r'\D'), '');

  static bool isValidPeruPhone(String input) {
    final clean = digitsOnly(input);
    return RegExp(r'^9\d{8}$').hasMatch(clean);
  }

  static String formatPeruPhone(String input) {
    final clean = digitsOnly(input);
    if (clean.length != 9) return input.trim();
    return '${clean.substring(0, 3)} ${clean.substring(3, 6)} ${clean.substring(6, 9)}';
  }

  static bool isValidEmail(String input) {
    return RegExp(r'^\S+@\S+\.\S+$').hasMatch(input.trim());
  }

  static int passwordStrength(String password) {
    var level = 0;
    if (password.length >= 8) level++;
    if (RegExp(r'[A-Z]').hasMatch(password)) level++;
    if (RegExp(r'\d').hasMatch(password)) level++;
    return level;
  }

  static bool isValidLuhn(String input) {
    final n = digitsOnly(input);
    if (n.length < 13 || n.length > 19) return false;
    var sum = 0;
    var alt = false;
    for (var i = n.length - 1; i >= 0; i--) {
      var d = int.parse(n[i]);
      if (alt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      alt = !alt;
    }
    return sum % 10 == 0;
  }

  static bool isValidExpiry(String input, {DateTime? now}) {
    final parts = input.trim().split('/');
    if (parts.length != 2) return false;
    final mm = int.tryParse(parts[0]);
    final yy = int.tryParse(parts[1]);
    if (mm == null || yy == null || parts[0].length != 2 || parts[1].length != 2) {
      return false;
    }
    if (mm < 1 || mm > 12 || yy < 0) return false;
    final ref = now ?? DateTime.now();
    // Valid through the end of month mm in year 2000 + yy (first day of next month > ref)
    final expLimit = DateTime(2000 + yy, mm + 1, 1);
    return expLimit.isAfter(ref);
  }

  static bool isValidCvv(String input) {
    final clean = digitsOnly(input);
    return RegExp(r'^\d{3,4}$').hasMatch(clean);
  }

  static String detectCardBrand(String number) {
    final clean = digitsOnly(number);
    if (clean.isEmpty) return 'Tarjeta';
    switch (clean[0]) {
      case '4':
        return 'Visa';
      case '5':
        return 'Mastercard';
      case '3':
        return 'Amex';
      default:
        return 'Tarjeta';
    }
  }

  static String formatCardNumberInput(String input) {
    var digits = digitsOnly(input);
    if (digits.length > 16) digits = digits.substring(0, 16);
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String formatExpiryInput(String input) {
    var digits = digitsOnly(input);
    if (digits.length > 4) digits = digits.substring(0, 4);
    if (digits.length > 2) {
      return '${digits.substring(0, 2)}/${digits.substring(2)}';
    }
    return digits;
  }
}

abstract final class SearchNormalizer {
  static const Map<String, String> _accentMap = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
  };

  /// Lowercases and removes accents from vowels while strictly preserving 'ñ'.
  static String normalize(String input) {
    final lower = input.toLowerCase();
    final sb = StringBuffer();
    for (var i = 0; i < lower.length; i++) {
      final ch = lower[i];
      sb.write(_accentMap[ch] ?? ch);
    }
    return sb.toString();
  }
}

abstract final class FnvHash {
  /// Exact 32-bit FNV-1a hash matching the HTML prototype.
  static int hash(String input) {
    var h = 0x811c9dc5;
    for (var i = 0; i < input.length; i++) {
      h ^= input.codeUnitAt(i);
      h = (h * 0x01000193) & 0xFFFFFFFF;
    }
    return h;
  }
}
