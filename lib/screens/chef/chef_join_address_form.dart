import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:foodapp_master/screens/chef/chef_home_screen.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/countries.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';

class ChefJoinAddressForm extends StatefulWidget {
  ChefJoinAddressForm(
      {@required this.tabController,
      @required this.phoneNumber,
      this.isCustomer});

  final TabController tabController;
  final String phoneNumber;
  final bool isCustomer;

  @override
  _ChefJoinAddressFormState createState() => _ChefJoinAddressFormState();
}

class _ChefJoinAddressFormState extends State<ChefJoinAddressForm> {
  final _addressFormKey = GlobalKey<FormState>();
  var _stateInput = TextEditingController();
  var _streetInput = TextEditingController();
  var _pinInput = TextEditingController();
  var _countryInput = TextEditingController();
  bool isCompleted = false;
  String _address;
  String _country;
  String _street;
  String _pinCode;
  String _state;

  bool _loading = false;
  String _message = '';

  void _fetchAddressData() async {
    setState(() {
      _loading = true;
    });
    var addressData = await LocationHelper().fetchAddressFromGeoCodeForJoin();
    if (addressData != null) {
      for (var item in addressData[0]['address_components']) {
        if (item['types'][0] == 'route') {
          setState(() {
            _streetInput.text = item['long_name'];
          });
        }
        if (item['types'][0] == 'postal_code') {
          setState(() {
            _pinInput.text = item['long_name'];
          });
        }
        if (item['types'][0] == 'administrative_area_level_1') {
          setState(() {
            _stateInput.text = item['long_name'];
          });
        }
        if (item['types'][0] == 'country') {
          setState(() {
            _countryInput.text = item['long_name'];
          });
        }
      }
    } else {
      Toast.show(
          "Couldn\' fetch address details, please enter manually", context,
          duration: Toast.LENGTH_LONG);
    }
    setState(() {
      _loading = false;
    });
    // FocusScope.of(context).unfocus();
  }

  void _fetchAddressWithPinCode() async {
    var addressData = await LocationHelper().fetchAddressWithPin(_pinCode);
    print(addressData);
    if (addressData != null) {
      for (var item in addressData[0]['address_components']) {
        if (item['types'][0] == 'administrative_area_level_1') {
          setState(() {
            _stateInput.text = item['long_name'];
          });
        }
        if (item['types'][0] == 'country') {
          setState(() {
            _countryInput.text = item['long_name'];
          });
        }
      }
    }
  }

  Widget buildAddressInput() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your address'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          labelTextStr: "Address".tr(),
          hintTextStr: "House No, Apartment Name",
          suffixIcon: Icons.gps_fixed,
          onIconTap: () {
            _fetchAddressData();
          }),
      onChanged: (value) {
        setState(() {
          _address = value;
        });
      },
      onSaved: (value) {
        setState(() {
          _address = value;
        });
      },
    );
  }

  // Widget buildCountryInput() {
  //   return ButtonTheme(
  //     child: DropdownButton(
  //       underline: Divider(
  //         height: 0.0,
  //         thickness: 1.0,
  //         color: Colors.black38,
  //       ),
  //       isExpanded: true,
  //       style: TextStyle(
  //           fontFamily: 'Calibre', fontSize: 20.0, color: Colors.black),
  //       value: _country,
  //       onChanged: (value) {
  //         setState(() {
  //           _country = value;
  //         });
  //       },
  //       items: List.generate(
  //         kCountryList.length,
  //         (index) => DropdownMenuItem<String>(
  //           value: kCountryList[index],
  //           child: Text(
  //             '''${kCountryList[index]}''',
  //             overflow: TextOverflow.ellipsis,
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget buildStreetInput() {
    return TextFormField(
      controller: _streetInput,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your street name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Street".tr(),
        hintTextStr: "Street",
      ),
      onSaved: (value) {
        setState(() {
          _street = value;
        });
      },
    );
  }

  Widget buildPinCodeInput() {
    return TextFormField(
      controller: _pinInput,
      maxLength: 6,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your pincode'.tr();
        }
        if (value.isNotEmpty) {
          if (value.length < 5 || value.length > 6) {
            return 'Please enter a valid pincode'.tr();
          }
        }

        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Pin".tr(),
        hintTextStr: "Pin",
      ),
      onChanged: (value) {
        setState(() {
          _pinCode = value;
        });
      },
      onSaved: (value) {
        setState(() {
          _pinCode = value;
        });
      },
    );
  }

  Widget buildStateInput() {
    return TextFormField(
      controller: _stateInput,
      style: kInputTextStyle,
      onTap: () {
        _fetchAddressWithPinCode();
      },
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your state name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "State".tr(),
        hintTextStr: "State",
      ),
      onSaved: (value) {
        setState(() {
          _state = value;
        });
      },
    );
  }

  Widget buildCountryInput() {
    return TextFormField(
      controller: _countryInput,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your country name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Country".tr(),
        hintTextStr: "Country",
      ),
      onSaved: (value) {
        setState(() {
          _country = value;
        });
      },
    );
  }

  Widget submitButton() {
    return LargeButton(
      onPressed: () async {
        if (_addressFormKey.currentState.validate()) {
          _addressFormKey.currentState.save();
          isCompleted = true;
          SharedPreferences prefs = await SharedPreferences.getInstance();
          Map userJoinAddressData = {
            'address': _address,
            'country': _country,
            'street': _street,
            'pincode': _pinCode,
            'state': _state,
          };

          prefs.setString(
              'userJoinAddressData', jsonEncode(userJoinAddressData));

          register();
        }
      },
      text: 'SUBMIT'.tr(),
    );
  }

  _registerChef(CountryDataModel countryData) async {
    setState(() {
      _loading = true;
    });
    var chefRegister = await UserAccount().registerChef(countryData);
    setState(() {
      _loading = false;
    });
    if (chefRegister == true) {
      //get user data
      UserModel userData =
          await UserData().getChefData(phoneNumber: '${widget.phoneNumber}');
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('userPhone', userData.user.phoneNumber);
      prefs.setString('userId', userData.user.userId);
      prefs.setString('userEmail', userData.user.email);
      // prefs.setString('customerPhone', userData.user.phoneNumber);
      // prefs.setString('customerId', userData.user.userId);
      // prefs.setString('customerEmail', userData.user.email);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) {
          return ChefHomeScreen();
        }),
      );
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
      print('Something went wrong, please try again');
    }
  }

  _convertToChef() async {
    setState(() {
      _loading = true;
    });
    //get user data

    Map userData =
        await UserData().getCustomerData(phoneNumber: '${widget.phoneNumber}');
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String customerId = userData['User']['userId'];
    String customerPhone = userData['User']['phoneNumber'];
    String customerEmail = userData['User']['email'];
    var chefRegister = await UserAccount().convertToChef(customerId);
    setState(() {
      _loading = false;
    });
    if (chefRegister == true) {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('userPhone', customerPhone);
      prefs.setString('userId', customerId);
      prefs.setString('userEmail', customerEmail);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) {
          return ChefHomeScreen();
        }),
      );
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
      print('Something went wrong, please try again');
    }
  }

  void register() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map userJoinDocumentsData = {
      'profileImage': null,
      'documentType': null,
      'document': null,
      'videos': [],
    };
    prefs.setString('userJoinDocumentsData', jsonEncode(userJoinDocumentsData));
    Map userJoinBankData = {
      'bankname': null,
      'accountNumber': null,
      'ifsc_code': null,
    };
    prefs.setString('userJoinBankData', jsonEncode(userJoinBankData));
    if (widget.isCustomer == true) {
      print('converting customer');
      _convertToChef();
    } else {
      CountryDataModel countryData =
          await CountryDataProvider().getCountryData();
      if (countryData != null) {
        _registerChef(countryData);
      } else {
        Toast.show(
            'Please provide location permission to get your current country',
            context,
            duration: Toast.LENGTH_LONG);
      }
    }
  }

  @override
  void dispose() {
    _stateInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
                  width: double.infinity,
                  child: Form(
                    key: _addressFormKey,
                    child: Column(
                      children: [
                        buildAddressInput(),
                        SizedBox(height: 25.0),
                        buildStreetInput(),
                        SizedBox(height: 25.0),
                        buildPinCodeInput(),
                        SizedBox(height: 10.0),
                        buildStateInput(),
                        SizedBox(height: 25.0),
                        buildCountryInput(),
                        SizedBox(height: 30.0),
                        if (_address != '')
                          FlatButton.icon(
                            onPressed: () async {
                              LocationResult result = await showLocationPicker(
                                  context, kGoogleApiKey);
                            },
                            icon: Icon(Icons.location_on),
                            label: Text(
                                    'Use this as pickup location'.toUpperCase())
                                .tr(),
                          )
                      ],
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 5.0),
            Container(child: submitButton()),
            SizedBox(height: 20.0),
            ShowMessage(
              message: _message,
              isError: true,
            ),
            SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}
