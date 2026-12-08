import 'package:shared_preferences/shared_preferences.dart';

/// Starts every test with an in-memory SharedPreferences store.
void mockPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.setMockInitialValues(Map<String, Object>.of(values));
}
