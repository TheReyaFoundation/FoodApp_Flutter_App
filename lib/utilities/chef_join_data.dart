import 'package:shared_preferences/shared_preferences.dart';

class ChefJoinData {
  void getData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String appId = prefs.getString('appId') ?? '';
    String requestType = prefs.getString('requestType') ?? '';
    String type = prefs.getString('type') ?? '';
    String otpValue = prefs.getString('otpValue') ?? '';
    String name = prefs.getString('name') ?? '';
    String phoneNumber = prefs.getString('phone') ?? '';
    String email = prefs.getString('email') ?? '';
    String address = prefs.getString('address') ?? '';
    String country = prefs.getString('country') ?? '';
    String street = prefs.getString('street') ?? '';
    String pincode = prefs.getString('pincode') ?? '';
    String bankname = prefs.getString('bankname') ?? '';
    String accountNumber = prefs.getString('accountNumber') ?? '';
    String ifsc_code = prefs.getString('ifsc_code') ?? '';
  }

  setData(String dataKey, String value) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString(dataKey, value);
  }
}
