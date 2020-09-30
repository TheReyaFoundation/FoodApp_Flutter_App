import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/countries.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ChefJoinAddressForm extends StatefulWidget {
  ChefJoinAddressForm({@required this.tabController});

  final TabController tabController;

  @override
  _ChefJoinAddressFormState createState() => _ChefJoinAddressFormState();
}

class _ChefJoinAddressFormState extends State<ChefJoinAddressForm> {
  final _addressFormKey = GlobalKey<FormState>();
  var _stateInput = TextEditingController();
  bool isCompleted = false;
  String _address;
  String _country = 'India';
  String _street;
  String _pinCode;
  String _state;

  void _fetchAddressData() async {
    var addressData = await LocationHelper().fetchAddressData(_address);
    for (var item in addressData[0]['address_components']) {
      print(item);
      if (item['types'][0] == 'administrative_area_level_1') {
        setState(() {
          _stateInput.text = item['long_name'];
        });
      }
    }
  }

  Widget buildAddressInput() {
    return TextFormField(
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your address';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Address",
        hintTextStr: "Address",
        // suffixIcon: Icons.gps_fixed,
      ),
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

  Widget buildCountryInput() {
    return ButtonTheme(
      child: DropdownButton(
        underline: Divider(
          height: 0.0,
          thickness: 1.0,
          color: Colors.black38,
        ),
        isExpanded: true,
        style: TextStyle(
            fontFamily: 'Calibre', fontSize: 20.0, color: Colors.black),
        value: _country,
        onChanged: (value) {
          setState(() {
            _country = value;
          });
        },
        items: List.generate(
          kCountryList.length,
          (index) => DropdownMenuItem<String>(
            value: kCountryList[index],
            child: Text(
              '''${kCountryList[index]}''',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  // Widget buildCountryInput() {
  //   return TextFormField(
  //     style: kInputTextStyle,
  //     validator: (value) {
  //       if (value.isEmpty) {
  //         return 'please enter your country';
  //       }
  //       return null;
  //     },
  //     decoration: InputStyle.textFieldStyle(
  //       labelTextStr: "Country",
  //       hintTextStr: "Country",
  //       suffixIcon: Icons.arrow_drop_down,
  //     ),
  //     onSaved: (value) {
  //       setState(() {
  //         _country = value;
  //       });
  //     },
  //   );
  // }

  Widget buildStreetInput() {
    return TextFormField(
      onTap: _fetchAddressData,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your street name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Street",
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
      maxLength: 6,
      style: kInputTextStyle,
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your pincode';
        }
        if (value.isNotEmpty) {
          if (value.length < 6 || value.length > 6) {
            return 'Please enter a valid pincode';
          }
        }

        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "Pin",
        hintTextStr: "Pin",
      ),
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
      validator: (value) {
        if (value.isEmpty) {
          return 'please enter your state name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        labelTextStr: "State",
        hintTextStr: "State",
      ),
      onSaved: (value) {
        setState(() {
          _state = value;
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

          widget.tabController.animateTo(widget.tabController.index + 1);
        }
      },
      text: 'NEXT',
    );
  }

  @override
  void dispose() {
    _stateInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              width: double.infinity,
              child: Form(
                key: _addressFormKey,
                child: Column(
                  children: [
                    buildAddressInput(),
                    SizedBox(height: 25.0),
                    buildCountryInput(),
                    SizedBox(height: 25.0),
                    buildStreetInput(),
                    SizedBox(height: 25.0),
                    buildPinCodeInput(),
                    SizedBox(height: 10.0),
                    buildStateInput(),
                    SizedBox(height: 30.0),
                    if (_address != '')
                      FlatButton.icon(
                          onPressed: () async {
                            LocationResult result = await showLocationPicker(
                                context, kGoogleApiKey);
                          },
                          icon: Icon(Icons.location_on),
                          label:
                              Text('Use this as pickup location'.toUpperCase()))
                  ],
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 5.0),
        Container(
          child: submitButton(),
        ),
        SizedBox(height: 15.0),
      ],
    );
  }
}
