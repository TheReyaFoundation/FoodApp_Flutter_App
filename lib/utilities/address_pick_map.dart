import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import '../models/user_model.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as latlng;
import 'constants.dart';

String newAddress = '';
double lat = 0;
double long = 0;

class PickedAddressData {
  PickedAddressData(
      {required this.address, required this.lat, required this.long});
  final String address;
  final double lat;
  final double long;
}

Future<PickedAddressData?> pickAddress(
    BuildContext context, Map<String, dynamic> user) async {
  newAddress = '';
  lat = 0;
  long = 0;
  LocationResult? result =
      await showLocationPicker(context, kGoogleApiKey, language: 'en');
  // AddressResult result =
  //     await  await showGoogleMapLocationPicker(
  //       context: context,
  //       apiKey: kGoogleApiKey,
  //       language: 'en',
  //       pinWidget: const Icon(Icons.location_pin,color: Colors.red,size: 55,),
  //       appBarTitle: 'Pick your address',
  //       searchHint: 'Search your address',
  //       addressTitle: 'Delivery Address',
  //       initialLocation: const latlng.LatLng(28.7041, 77.1025),
  //       confirmButtonText: 'Location confirmation',
  //       country: 'in',
  //       addressPlaceHolder: 'Move the map',
  //       confirmButtonColor: Colors.red,
  //       pinColor: Colors.blue,
  //       confirmButtonTextColor: Colors.black,
  //     );
  User userData = User.fromJson(user);
  if (result != null) {
    lat = result.latLng!.latitude;
    long = result.latLng!.longitude;
    await _showAddressConfirmDialog(context, result, userData);

    PickedAddressData addressData =
        PickedAddressData(address: newAddress, lat: lat, long: long);
    return addressData;
  }
  return null;
}

_showAddressConfirmDialog(
    BuildContext context, LocationResult addressData, User userData) async {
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
  final LocationResult addressData;
  final User userData;
  final Function(bool value, String address) onUpdated;

  const ConfirmAddressDialogue(
      {required this.addressData,
      required this.userData,
      required this.onUpdated});
  @override
  _ConfirmAddressDialogueState createState() => _ConfirmAddressDialogueState();
}

class _ConfirmAddressDialogueState extends State<ConfirmAddressDialogue> {
  String? _address;
  @override
  initState() {
    super.initState();
    _address = widget.addressData.formattedAddress;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm Address').tr(),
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
              decoration: const InputDecoration(
                filled: true,
                border: InputBorder.none,
              ),
            )
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel').tr(),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        if (_address != null)
        if (_address != '' && _address!.length > 20)
          TextButton(
            child: const Text('Confirm').tr(),
            onPressed: () async {
              Navigator.of(context).pop();
              widget.onUpdated(true, _address!);
              setState(() {
                _address = '';
              });
            },
          ),
      ],
    );
  }
}
