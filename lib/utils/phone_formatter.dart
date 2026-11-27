class PhoneFormatter {
  /// 08123456789 / 8123456789 / 628123456789 -> +628123456789
  static String normalizePhone(String raw) {
    final p = raw.replaceAll(RegExp(r'[\s\-().]'), '');
    if (p.startsWith('+')) return p;
    if (p.startsWith('0')) return '+62${p.substring(1)}';
    if (p.startsWith('62')) return '+$p';
    return '+62$p';
  }
}