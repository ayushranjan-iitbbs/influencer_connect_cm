class Validators {
  static bool isValidIndianMobile(String v) {
    final s = v.replaceAll(RegExp(r'\D'), '');
    return RegExp(r'^[6-9]\d{9}$').hasMatch(s);
  }

  static String normalizeMobile(String v) {
    final s = v.replaceAll(RegExp(r'\D'), '');
    if (s.length == 10) return '91$s';
    return s;
  }

  static bool isValidEmail(String v) =>
      RegExp(r'^[\w.\-]+@[\w\-]+\.[\w.\-]+$').hasMatch(v.trim());
}
