import 'package:foodapp_master/services/locationHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:foodapp_master/models/country_data_model.dart';

class CountryDataProvider {
  Future<CountryDataModel> getCountryData() async {
    var countryData = await LocationHelper().fetchCountryFromGeoCode();
    if (countryData != null) {
      String countryCode = countryData['short_name'];
      if (countryCode == 'IN') {
        CountryDataModel countryData = CountryDataModel(
            currency: '₹', countryCode: 'IN', countryName: 'India');
        return countryData;
      } else {
        CountryDataModel countryData = CountryDataModel(currency: '\$');
        return countryData;
      }
    } else {
      return null;
    }
  }
}
