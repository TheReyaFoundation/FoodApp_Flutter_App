import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_map_location_picker_flutter/google_map_location_picker_flutter.dart';
import '../../../../models/user_model.dart';

class ConfirmAddressDialogue extends StatefulWidget {
  final AddressResult addressData;
  final User userData;
  final Function(bool value, String address)? onUpdated;

  const ConfirmAddressDialogue(
      {required this.addressData, required this.userData, this.onUpdated});
  @override
  _ConfirmAddressDialogueState createState() => _ConfirmAddressDialogueState();
}

class _ConfirmAddressDialogueState extends State<ConfirmAddressDialogue> {
  late String _address;
  initState() {
    super.initState();
    _address = widget.addressData.address;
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
              widget.onUpdated!(true, _address);
              setState(() {
                _address = 'Address not found';
              });
            },
          ),
      ],
    );
  }
}
