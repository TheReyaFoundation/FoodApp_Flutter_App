import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:rflutter_alert/rflutter_alert.dart';
import 'package:foodapp_master/components/upload_box_two.dart';

class ChefIdUploadDialog extends StatefulWidget {
  ChefIdUploadDialog({this.context});

  final context;

  final documentsList = ['Aadhar Card', 'Voter Id Card', 'Pan Card', 'Others'];
  uploadImageAlert(context) {
    String selectedDocument;
    Alert(
        title: 'ADD IMAGE',
        context: context,
        content: Column(
          children: [
            DropdownButtonFormField(
              hint: Text('Select Id Type'),
              value: selectedDocument,
              onChanged: (value) {},
              items: documentsList.map((String value) {
                return DropdownMenuItem(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
            ),
            SizedBox(height: 10.0),
            InkWell(onTap: () {}, child: UploadBoxTwo(height: 100.0)),
            SizedBox(height: 10.0),
            Row(
              children: [
                Icon(
                  Icons.check_circle,
                  size: 18.0,
                  color: kSecondaryLabelColor,
                ),
                SizedBox(width: 10.0),
                Text(
                  'Use this as address proof',
                  style: kSmallLabelStyle,
                )
              ],
            )
          ],
        ),
        buttons: [
          DialogButton(
            color: kButtonColor,
            onPressed: () async {
              Navigator.pop(context);
            },
            child: Text(
              'ADD',
              style: kButtonTextStyle,
            ),
          )
        ]).show();
  }

  @override
  _ChefIdUploadDialogState createState() => _ChefIdUploadDialogState();
}

class _ChefIdUploadDialogState extends State<ChefIdUploadDialog> {
  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
