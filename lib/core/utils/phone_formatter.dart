class PhoneFormatter {
  static String format(String? input) {
    if (input == null || input.isEmpty) return '';
    String digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    if (digits.startsWith('251')) {
      digits = digits.substring(3);
    }
    if (digits.length == 9) {
      return '+251$digits';
    }
    if (input.startsWith('+251') && digits.length == 12) {
      return '+251${digits.substring(3)}';
    }
    return input;
  }

  static String formatDisplay(String? input) {
    final formatted = format(input);
    if (formatted.length == 13 && formatted.startsWith('+251')) {
      // +251 94 675 1152
      return '${formatted.substring(0, 4)} ${formatted.substring(4, 6)} ${formatted.substring(6, 9)} ${formatted.substring(9)}';
    }
    return input ?? '';
  }

  static bool isValidEthiopianPhone(String? input) {
    if (input == null || input.isEmpty) return false;
    final formatted = format(input);
    return formatted.startsWith('+2519') && formatted.length == 13;
  }
}
