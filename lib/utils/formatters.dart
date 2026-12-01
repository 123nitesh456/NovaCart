/// Converts an API price such as `9.99` to whole cents.
///
/// All cart arithmetic uses integers so totals never suffer from
/// floating-point rounding errors.
int priceToCents(double price) => (price * 100).round();

/// Formats cents as a dollar amount, for example `123456` -> `$1,234.56`.
String formatCents(int cents) {
  final sign = cents < 0 ? '-' : '';
  final absolute = cents.abs();
  final dollars = (absolute ~/ 100).toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (match) => ',',
      );
  final remainder = (absolute % 100).toString().padLeft(2, '0');
  return '$sign\$$dollars.$remainder';
}

/// Turns a slug such as `home-decoration` into `Home Decoration`.
String titleCaseSlug(String slug) => slug
    .split('-')
    .where((word) => word.isNotEmpty)
    .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
    .join(' ');

String greetingFor(DateTime time) {
  if (time.hour < 12) return 'Good morning';
  if (time.hour < 17) return 'Good afternoon';
  return 'Good evening';
}
