import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:location/location.dart' as gps;
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../../components/large_button.dart';
import '../../../components/show_message.dart';
import '../../../main.dart';
import '../../../models/country_data_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/country_data_provider.dart';
import '../../../services/locationHelper.dart';
import '../../../services/user_account.dart';
import '../../../services/user_data.dart';
import '../../../utilities/input_decoration_style.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';
import '../chef_main_screen.dart';

class ChefJoinAddressForm extends StatefulWidget {
  const ChefJoinAddressForm(
      {super.key,
      required this.tabController,
      required this.phoneNumber,
      this.isCustomer});

  final TabController tabController;
  final String phoneNumber;
  final bool? isCustomer;

  @override
  State<ChefJoinAddressForm> createState() => _ChefJoinAddressFormState();
}

class _ChefJoinAddressFormState extends State<ChefJoinAddressForm> {
  gps.Location location = gps.Location();
  final _addressFormKey = GlobalKey<FormState>();
  final _stateInput = TextEditingController();
  final _streetInput = TextEditingController();
  final _pinInput = TextEditingController();
  final _countryInput = TextEditingController();
  bool isCompleted = false;
  String _address = '';
  String _country = '';
  String _street = '';
  String _pinCode = '';
  String _state = '';

  bool _loading = false;
  String _message = '';

  //this will fetch current location of the device and fill the form
  void _fetchAddressData() async {
    setState(() {
      _loading = true;
    });
    print("enter this funnction");
    var addressData = await LocationHelper().fetchAddressFromGeoCodeForJoin();
    print("addressData $addressData");
    if (addressData != null) {
      print("+++++++++++++++++++++++++addressData $addressData");
      for (var item in addressData[4]['address_components']) {
        print("-----------");
        print(item['types'][0]);
        if (item['types'][0] == 'route') {
          setState(() {
            print("----------");
            print(item['long_name']);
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
      Fluttertoast.showToast(
          msg: "Unable to fetch address details, please enter manually",
          toastLength: Toast.LENGTH_LONG);
    }
    setState(() {
      _loading = false;
    });
  }

  // this will fetch address with pin code and fill the form
  void _fetchAddressWithPinCode() async {
    var addressData = await LocationHelper().fetchAddressWithPin(_pinCode);
    // // // print(addressData);
    if (addressData != null) {
      for (var item in addressData[0]['address_components']) {
        if (item['types'][0] == 'administrative_area_level_1') {
          setState(() {
            // // // print("item['long_name'] ${item['long_name']}");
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
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your address'.tr();
          }
        }
        return null;
      },
      decoration: InputDecoration(
        label: Text("Address"),
        hintText: "House No, Apartment Name",
        suffixIcon: IconButton(
          onPressed: () {
            _fetchAddressData();
          },
          icon: Icon(Icons.gps_fixed),
        ),

        // Icons.gps_fixed,
        // onIconTap: () {
        //   print("on tap work");
        //   _fetchAddressData();
        // }
      ),
      onChanged: (value) {
        setState(() {
          _address = value;
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _address = value;
          });
        }
      },
    );
  }

  Widget buildStreetInput(ThemeData theme) {
    return TextFormField(
      controller: _streetInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your street name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Street".tr(),
        hintTextStr: "Street",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _street = value;
          });
        }
      },
    );
  }

  Widget buildPinCodeInput(ThemeData theme) {
    return TextFormField(
      controller: _pinInput,
      maxLength: 6,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your pincode'.tr();
          }
          if (value.isNotEmpty) {
            if (value.length < 5 || value.length > 6) {
              return 'Please enter a valid pincode'.tr();
            }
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
          // // // print("value.length $value}");
          if (value.length == 6) {
            _fetchAddressWithPinCode();
            _pinCode = value;
          } else if (value.isEmpty) {
            _stateInput.text = "";
            _countryInput.text = "";
          }
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _pinCode = value;
          });
        }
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
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your state name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "State".tr(),
        hintTextStr: "State",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _state = value;
          });
        }
      },
    );
  }

  Widget buildCountryInput(ThemeData theme) {
    return TextFormField(
      controller: _countryInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'please enter your country name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Country".tr(),
        hintTextStr: "Country",
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _country = value;
          });
        }
      },
    );
  }

  Widget submitButton() {
    return LargeButton(
      onPressed: () async {
        if (_addressFormKey.currentState!.validate()) {
          _addressFormKey.currentState?.save();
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
      UserModel? userData =
          await UserData().getChefData(phoneNumber: widget.phoneNumber);
      PreferenceUtils.setString('userPhone', userData!.user.phoneNumber);
      PreferenceUtils.setString('userId', userData.user.userId);
      PreferenceUtils.setString('userEmail', userData.user.email);

      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) {
          return const ChefMainScreen();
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
        await UserData().getCustomerData(phoneNumber: widget.phoneNumber);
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
          return const ChefMainScreen();
        }),
      );
    } else {
      setState(() {
        _message = 'Something went wrong, please check the forms & try again';
      });
      // // // print('Something went wrong, please try again');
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
      CountryDataModel? countryData =
          await CountryDataProvider().getCountryData();
      if (countryData != null) {
        _registerChef(countryData);
      } else {
        // Toast.show(
        //     'Go to Settings and Please provide location permission to move forward',
        //     context,
        //     duration: Toast.LENGTH_LONG);
        return showLocationPermissionDeniedDialog(context);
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 20.0),
                  width: double.infinity,
                  child: Form(
                    key: _addressFormKey,
                    child: Column(
                      children: [
                        buildAddressInput(theme),
                        const SizedBox(height: 25.0),
                        buildStreetInput(theme),
                        const SizedBox(height: 25.0),
                        buildPinCodeInput(theme),
                        const SizedBox(height: 10.0),
                        buildStateInput(theme),
                        const SizedBox(height: 25.0),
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
            const SizedBox(height: 5.0),
            Container(child: submitButton()),
            const SizedBox(height: 20.0),
            ShowMessage(
              message: _message,
              isError: true,
            ),
            const SizedBox(height: 10.0),
          ],
        ),
      ),
    );
  }
}
