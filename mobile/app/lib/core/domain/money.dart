/// Money helpers. Every amount in the app is an `int` of paise (minor units)
/// with a currency code; the API sends and receives decimal strings.
abstract final class Money {
  static const String defaultCurrency = 'INR';
  static const int paisePerRupee = 100;

  /// Largest amount the server accepts (₹9,999,999,999).
  static const int maxPaise = 999999999900;

  static final RegExp _decimal = RegExp(r'^(-?)(\d+)(?:\.(\d+))?$');

  /// "100" → 10000, "33.3" → 3330, "33.34" → 3334. Extra decimals are cut.
  /// Throws [FormatException] on anything else.
  static int parsePaise(String value) {
    final match = _decimal.firstMatch(value.trim());
    if (match == null) {
      throw FormatException('Bad amount', value);
    }
    final rupees = int.parse(match.group(2) ?? '0');
    final fraction = (match.group(3) ?? '').padRight(2, '0').substring(0, 2);
    final paise = rupees * paisePerRupee + int.parse(fraction);
    return match.group(1) == '-' ? -paise : paise;
  }

  /// Amounts in `/dashboard/analytics` are JSON numbers in rupees.
  static int fromRupees(num rupees) => (rupees * paisePerRupee).round();

  /// 3330 → "33.30". Used for every amount sent to the API.
  static String toApiAmount(int paise) {
    final abs = paise.abs();
    final sign = paise < 0 ? '-' : '';
    final fraction = (abs % paisePerRupee).toString().padLeft(2, '0');
    return '$sign${abs ~/ paisePerRupee}.$fraction';
  }
}
