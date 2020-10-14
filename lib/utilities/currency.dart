import 'package:shared_preferences/shared_preferences.dart';

class CurrencyProvider {
  Future<String> getCurrency() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    //get country code
    String countryCode = prefs.getString('countryCode');
    if (countryCode == 'IN') {
      String currency = '₹';
      return currency;
    } else {
      String currency = '\$';
      return currency;
    }
  }
}
