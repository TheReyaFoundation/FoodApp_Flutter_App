import 'package:flutter/material.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'constants.dart';
import 'package:cricview/models/user_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/screens/customer/customer_address_screen.dart';

String newAddress = '';
double lat = 0;
double long = 0;

class PickedAddressData {
  PickedAddressData(
      {@required this.address, @required this.lat, @required this.long});
  final String address;
  final double lat;
  final double long;
}

Future<PickedAddressData> pickAddress(BuildContext context, Map user) async {
  newAddress = '';
  lat = 0;
  long = 0;
  print('************23address pick');
  // LocationResult result = await showLocationPicker(context, kGoogleApiKey,);
  Map result = await  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => CustomerAddressScreen(),
    ),
  );
  print('-------$result---------');

  User userData = User.fromJson(user);
  if (result != null) {
    // lat = result.latLng.latitude;
    // long = result.latLng.longitude;
    lat = double.parse(result['lati']);
    long = double.parse(result['longi']);
    await _showAddressConfirmDialog(context, result, userData);
  }

  PickedAddressData addressData =
      PickedAddressData(address: newAddress, lat: lat, long: long);
  return addressData;
}

void _showAddressConfirmDialog(
    BuildContext context, Map addressData, User userData) async {
  print('********************$addressData');
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // user must tap button!
    builder: (BuildContext context) {
      return ConfirmAddressDialogue(
        addressData: addressData,
        userData: userData,
        onUpdated: (value, address) async {
          if (value == true) {
            newAddress = address;
            // bool addAddress = await _addPickUpLocation(addressData, address);
            // if (addAddress == true) {
            //   _getUserData();
            // }
          }
        },
      );
    },
  );
}

class ConfirmAddressDialogue extends StatefulWidget {
  final Map addressData;
  final User userData;
  final Function(bool value, String address) onUpdated;

  const ConfirmAddressDialogue(
      {this.addressData, @required this.userData, this.onUpdated});
  @override
  _ConfirmAddressDialogueState createState() => _ConfirmAddressDialogueState();
}

class _ConfirmAddressDialogueState extends State<ConfirmAddressDialogue> {
  String _address;
  initState() {
    super.initState();
    String address = widget.addressData['address'].toString()+','+widget.addressData['street'].toString()+','+widget.addressData['pincode'].toString()+','+widget.addressData['state'].toString()+','+widget.addressData['country'].toString();
   print(address);
    _address = address;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Confirm Address').tr(),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextFormField(
              initialValue: _address,
              minLines: 2,
              maxLines: 3,
              onChanged: (value) {
                setState(() {
                  _address = value;
                });
              },
              decoration: InputDecoration(
                filled: true,
                border: InputBorder.none,
              ),
            )
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: Text('Cancel').tr(),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        if (_address != null && _address.length > 20)
          TextButton(
            child: Text('Confirm').tr(),
            onPressed: () async {
              Navigator.of(context).pop();
              widget.onUpdated(true, _address);
              setState(() {
                _address = null;
              });
            },
          ),
      ],
    );
  }
}
