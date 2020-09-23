import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/countries.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChefJoinAddressForm extends StatefulWidget {
  ChefJoinAddressForm({@required this.tabController});

  final TabController tabController;

  @override
  _ChefJoinAddressFormState createState() => _ChefJoinAddressFormState();
}

class _ChefJoinAddressFormState extends State<ChefJoinAddressForm> {
  final _addressFormKey = GlobalKey<FormState>();
  bool isCompleted;
  String _address;
  String _country = 'India';
  String _street;
  String _pinCode;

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

  Widget submitButton() {
    return LargeButton(
      onPressed: () async {
        if (_addressFormKey.currentState.validate()) {
          _addressFormKey.currentState.save();
          SharedPreferences prefs = await SharedPreferences.getInstance();
          Map userJoinAddressData = {
            'address': _address,
            'country': _country,
            'street': _street,
            'pincode': _pinCode,
          };

          prefs.setString(
              'userJoinAddressData', jsonEncode(userJoinAddressData));

          isCompleted = true;
          widget.tabController.animateTo(widget.tabController.index + 1);
        }
      },
      text: 'NEXT',
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
              SizedBox(height: 30.0),
              submitButton(),
            ],
          ),
        ),
      ),
    );
  }
}
