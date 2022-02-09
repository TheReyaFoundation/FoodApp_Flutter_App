import 'dart:convert';
import 'package:app_settings/app_settings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/country_data_provider.dart';
import 'package:foodapp_master/screens/chef/chef_main_screen.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:location/location.dart' as gps;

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
  gps.Location location = new gps.Location();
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

  //this will fetch current location of the device and fill the form
  void _fetchAddressData() async {
    setState(() {
      _loading = true;
    });
    var addressData = await LocationHelper().fetchAddressFromGeoCodeForJoin();
    print("addressData $addressData");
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
          "Unable to fetch address details, please enter manually", context,
          duration: Toast.LENGTH_LONG);
    }
    setState(() {
      _loading = false;
    });
  }

  // this will fetch address with pin code and fill the form
  void _fetchAddressWithPinCode() async {
    var addressData = await LocationHelper().fetchAddressWithPin(_pinCode);
    print(addressData);
    if (addressData != null) {
      for (var item in addressData[0]['address_components']) {
        if (item['types'][0] == 'administrative_area_level_1') {
          setState(() {
            print("item['long_name'] ${item['long_name']}");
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

  Widget buildAddressInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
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

  Widget buildStreetInput(ThemeData theme) {
    return TextFormField(
      controller: _streetInput,
      style: theme.textTheme.bodyText1,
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

  Widget buildPinCodeInput(ThemeData theme) {
    return TextFormField(
      controller: _pinInput,
      maxLength: 6,
      style: theme.textTheme.bodyText1,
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
          print("value.length $value}");
          if(value.length == 6) {
            _fetchAddressWithPinCode();
            _pinCode = value;
          }else if(value.length == 0){
            _stateInput.text = "";
            _countryInput.text = "";
          }
        });
      },
      onSaved: (value) {
        setState(() {
          _pinCode = value;
        });
      },
    );
  }

  Widget buildStateInput(ThemeData theme) {
    return TextFormField(
      controller: _stateInput,
      style: theme.textTheme.bodyText1,
      // onTap: () {
        // _fetchAddressWithPinCode();
      // },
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

  Widget buildCountryInput(ThemeData theme) {
    return TextFormField(
      controller: _countryInput,
      style: theme.textTheme.bodyText1,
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
          Map userJoinAddressData = {
            'address': _address,
            'country': _country,
            'street': _street,
            'pincode': _pinCode,
            'state': _state,
          };

          PreferenceUtils.setString(
              'userJoinAddressData', jsonEncode(userJoinAddressData));

          register(context);
        }
      },
      text: 'SUBMIT'.tr(),
    );
  }

  //Register chef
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
      PreferenceUtils.setString('userPhone', userData.user.phoneNumber);
      PreferenceUtils.setString('userId', userData.user.userId);
      PreferenceUtils.setString('userEmail', userData.user.email);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) {
          return ChefMainScreen();
        }),
      );
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
    }
  }

  // if the user is already registered as customer and then tries to register as chef
  _convertToChef() async {
    setState(() {
      _loading = true;
    });
    //get user data
    Map userData =
        await UserData().getCustomerData(phoneNumber: '${widget.phoneNumber}');
    String customerId = userData['User']['userId'];
    String customerPhone = userData['User']['phoneNumber'];
    String customerEmail = userData['User']['email'];
    var chefRegister = await UserAccount().convertToChef(customerId);
    setState(() {
      _loading = false;
    });
    if (chefRegister == true) {
      PreferenceUtils.setString('userPhone', customerPhone);
      PreferenceUtils.setString('userId', customerId);
      PreferenceUtils.setString('userEmail', customerEmail);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) {
          return ChefMainScreen();
        }),
      );
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
      print('Something went wrong, please try again');
    }
  }

  void register(BuildContext context) async {
    Map userJoinDocumentsData = {
      'profileImage': null,
      'documentType': null,
      'document': null,
      'videos': [],
    };
    PreferenceUtils.setString(
        'userJoinDocumentsData', jsonEncode(userJoinDocumentsData));
    Map userJoinBankData = {
      'bankname': null,
      'accountNumber': null,
      'ifsc_code': null,
    };
    PreferenceUtils.setString('userJoinBankData', jsonEncode(userJoinBankData));
    if (widget.isCustomer == true) {
      _convertToChef();
    } else {
      CountryDataModel countryData =
          await CountryDataProvider().getCountryData();
      if (countryData != null) {
        _registerChef(countryData);
      } else {
        // Toast.show(
        //     'Go to Settings and Please provide location permission to move forward',
        //     context,
        //     duration: Toast.LENGTH_LONG);
        return showDialog<void>(
            context: context,
            barrierDismissible: false, //// user must tap button!
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Location Denied').tr(),
                content: SingleChildScrollView(
                  child: ListBody(
                    children: <Widget>[
                      Text('Go to Settings and Please provide location permission to move forward').tr(),
                    ],
                  ),
                ),
                actions: <Widget>[
                  TextButton(
                    child: Text('No Thanks').tr(),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),
                  TextButton(
                    child: Text('Settings').tr(),
                    onPressed: () {
                      Navigator.of(context).pop();
                      AppSettings.openAppSettings();
                    },
                  ),
                ],
              );
            });
      }
    }
  }

  @override
  void dispose() {
    _stateInput.dispose();
    _streetInput.dispose();
    _pinInput.dispose();
    _countryInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                        buildAddressInput(theme),
                        SizedBox(height: 25.0),
                        buildStreetInput(theme),
                        SizedBox(height: 25.0),
                        buildPinCodeInput(theme),
                        SizedBox(height: 10.0),
                        buildStateInput(theme),
                        SizedBox(height: 25.0),
                        buildCountryInput(theme),
                        // SizedBox(height: 30.0),
                        // if (_address != '')
                        //   FlatButton.icon(
                        //     onPressed: () async {
                        //       LocationResult result = await showLocationPicker(
                        //           context, kGoogleApiKey);
                        //     },
                        //     icon: Icon(Icons.location_on),
                        //     label: Text(
                        //             'Use this as pickup location'.toUpperCase())
                        //         .tr(),
                        //   )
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
