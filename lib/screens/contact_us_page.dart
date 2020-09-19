import 'package:flutter/material.dart';
import 'package:foodapp_master/components/big_button.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';

class ContactUsPage extends StatefulWidget {
  @override
  _ContactUsPageState createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Contact Us'),
      ),
      body: SafeArea(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          width: double.infinity,
          child: Form(
            child: Column(
              children: [
                // full name
                TextFormField(
                  decoration: InputStyle.textFieldStyle(
                      labelTextStr: "Name", hintTextStr: "Name"),
                ),
                SizedBox(height: 25.0),
                // email
                TextFormField(
                  decoration: InputStyle.textFieldStyle(
                      labelTextStr: "Email", hintTextStr: "Email"),
                ),
                SizedBox(height: 25.0),
                // Description
                TextFormField(
                  decoration: InputStyle.textFieldStyle(
                      labelTextStr: "Description", hintTextStr: "Description"),
                ),
                // basic form submit
                SizedBox(height: 25.0),
                Spacer(),
                BigButton(
                  onPress: () {},
                  pWidth: 200.0,
                  text: 'SEND',
                ),
                SizedBox(height: 20.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
