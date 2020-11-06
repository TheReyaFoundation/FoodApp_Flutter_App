import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/models/country_data_model.dart';

class CountryDataProvider {
  Future<CountryDataModel> getCountryData() async {
    var countryData = await LocationHelper().fetchCountryFromGeoCode();
    if (countryData != null) {
      String countryCode = countryData['short_name'];
      print(countryData['long_name']);
      if (countryCode == 'IN') {
        CountryDataModel countryData = CountryDataModel(
            currency: 'INR', countryCode: 'IN', countryName: 'India');
        return countryData;
      } else if (countryCode == 'CA') {
        CountryDataModel countryData = CountryDataModel(
            currency: 'CAD', countryCode: 'CA', countryName: 'Canada');
        return countryData;
      } else {
        CountryDataModel countryData = CountryDataModel(
            currency: 'USD', countryCode: countryCode, countryName: '');
        return countryData;
      }
    } else {
      return null;
    }
  }
}
