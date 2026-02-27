class ApiConfig {
  const ApiConfig._();

  // Override with:
  // flutter run --dart-define=API_BASE_URL=https://your-domain.com
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://aqueous-fortress-98392-f4793139e201.herokuapp.com',
  );
}
