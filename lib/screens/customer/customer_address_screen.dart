import 'package:flutter/material.dart';
import 'package:cricview/services/locationHelper.dart';
import 'package:toast/toast.dart';
import 'package:cricview/utilities/input_decoration_style.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/components/large_button.dart';
import 'package:flutter/cupertino.dart';
import 'package:cricview/components/show_message.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:geolocator/geolocator.dart';

class CustomerAddressScreen extends StatefulWidget {
  @override
  _CustomerAddressScreenState createState() => _CustomerAddressScreenState();
}

class _CustomerAddressScreenState extends State<CustomerAddressScreen> {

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
  String lati = '' ;
  String longi = '' ;
  bool _loading = false;
  String _message = '';

  void _fetchAddressData() async {
    setState(() {
      _loading = true;
    });
    var addressData = await LocationHelper().fetchAddressFromGeoCodeForJoin();
    if (addressData != null && addressData.length > 0) {
      print(addressData);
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

  void _fetchAddressWithPinCode() async {
    var addressData = (_pinCode!= null)?await LocationHelper().fetchAddressWithPin(_pinCode):null;
    print('*************---- $_pinCode');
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

  Widget buildStateInput(ThemeData theme) {
    return TextFormField(
      controller: _stateInput,
      style: theme.textTheme.bodyText1,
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

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  getLocation()async{
    Position position = await Geolocator().getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
    setState(() {
      lati = position.latitude.toString();
      longi = position.longitude.toString();
    });
  }

  @override
  void dispose() {
    _stateInput.dispose();
    _streetInput.dispose();
    _pinInput.dispose();
    _countryInput.dispose();
    super.dispose();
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
            "appId" : "cricview_ecom",
            'lati': lati,
            'longi': longi,
          };
          //
          // PreferenceUtils.setString('userJoinAddressData', jsonEncode(userJoinAddressData));
          // widget.tabController.animateTo(widget.tabController.index + 1);
          print(_address+','+_street+','+_pinCode+','+_state+','+_country);
          String address = _address+','+_street+','+_pinCode+','+_state+','+_country;
          Navigator.pop(context,userJoinAddressData);
        }
      },
      text: 'NEXT'.tr(),
    );
  }
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Column(
            children: [
              SizedBox(height: 50.0,),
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
                          SizedBox(height: 30.0),
                          // if (_address != '')
                          //   FlatButton.icon(
                          //     onPressed: () async {
                          //       LocationResult result = await showLocationPicker(
                          //           context, kGoogleApiKey);
                          //     },
                          //     icon: Icon(Icons.location_on),
                          //     label: Text(
                          //         'Use this as pickup location'.toUpperCase())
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
      ),
    );
  }

}
