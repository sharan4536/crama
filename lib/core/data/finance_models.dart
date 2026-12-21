const currencyChoices = <String, String>{
  'USD': 'USD · US dollar',
  'INR': 'INR · Indian rupee',
  'EUR': 'EUR · Euro',
  'GBP': 'GBP · British pound',
  'AUD': 'AUD · Australian dollar',
  'CAD': 'CAD · Canadian dollar',
  'SGD': 'SGD · Singapore dollar',
  'NZD': 'NZD · New Zealand dollar',
  'AED': 'AED · UAE dirham',
};
const countryChoices = <String, String>{
  'IN': 'India',
  'US': 'United States',
  'GB': 'United Kingdom',
  'AU': 'Australia',
  'CA': 'Canada',
  'SG': 'Singapore',
  'DE': 'Germany',
  'FR': 'France',
  'NZ': 'New Zealand',
  'AE': 'United Arab Emirates',
};
const financeCollections = [
  'invoices',
  'garments',
  'employees',
  'attendance',
  'payroll',
  'expenses',
  'credits',
  'retail_skus',
  'retail_sales',
  'retail_returns',
];
String dateOnly(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
String? validDate(String value) {
  final d = DateTime.tryParse(value);
  return d == null || dateOnly(d) != value
      ? 'Use a valid date in YYYY-MM-DD format.'
      : null;
}

Map<String, dynamic> defaultFinanceSettings(String currency) => {
  'country': 'US',
  'currency': currency,
  'timeZone': 'UTC',
  'taxMode': 'none',
  'taxBps': 0,
  'taxLabel': 'Tax',
  'invoicePrefix': 'INV',
};
({int subtotalCents, int taxCents}) inclusiveTaxParts(int total, int bps) {
  if (total < 0 || bps < 0 || bps > 10000) {
    throw ArgumentError('Invalid tax calculation');
  }
  final denominator = BigInt.from(10000 + bps);
  final subtotal =
      ((BigInt.from(total) * BigInt.from(10000) + denominator ~/ BigInt.two) ~/
              denominator)
          .toInt();
  return (subtotalCents: subtotal, taxCents: total - subtotal);
}
