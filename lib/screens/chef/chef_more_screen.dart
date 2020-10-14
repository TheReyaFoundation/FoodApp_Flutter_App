import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/custom_card.dart';
import 'package:foodapp_master/components/option_text_link.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/chef/chef_edit_profile_screen.dart';
import 'package:foodapp_master/screens/chef/chef_invited_members_page.dart';
import 'package:foodapp_master/screens/privacy_policy.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'package:foodapp_master/screens/terms_and_conditions.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:persistent_bottom_nav_bar/persistent-tab-view.dart';
import 'package:share/share.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:foodapp_master/screens/contact_us_page.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../help_screen.dart';

class ChefMoreScreen extends StatefulWidget {
  @override
  _ChefMoreScreenState createState() => _ChefMoreScreenState();
}

class _ChefMoreScreenState extends State<ChefMoreScreen> {
  bool _loading = false;
  User _userData;
  String _profileImageUrl;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  void _getUserData() async {
    setState(() => _loading = true);
    String getCurrentUserPhone = await UserData().getCurrentUserPhone();
    var userDetails =
        await UserData().getChefData(phoneNumber: getCurrentUserPhone);
    if (userDetails != null) {
      setState(() {
        _userData = userDetails.user;
        _loading = false;
      });
    }
    _getImageUrl();
  }

  void _getImageUrl() async {
    if (_userData != null && _userData.profileImage != null) {
      ProvideImage provideImage = ProvideImage();
      String url = await provideImage.getImageUrl(_userData.profileImage);
      setState(() {
        _profileImageUrl = url;
      });
    }
  }

  void _sendInvite() {
    Share.share('check out my website https://example.com',
        subject: 'Look what I\'ve made!');
  }

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('userPhone', null);
    // pushNewScreen(
    //   context,
    //   screen: SelectRoleScreen(),
    //   withNavBar: false, // OPTIONAL VALUE. True by default.
    //   pageTransitionAnimation: PageTransitionAnimation.cupertino,
    // );
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SelectRoleScreen()),
        (route) => false);
    // pushDynamicScreen(
    //   context,
    //   withNavBar: false,
    //   screen: Navigator.pushReplacement(
    //       context, MaterialPageRoute(builder: (context) => SelectRoleScreen())),
    // );
    // pushNewScreenWithRouteSettings(context,
    //     withNavBar: false,
    //     screen: SelectRoleScreen(),
    //     settings: RouteSettings(
    //         name: SelectRoleScreen.id,
    //         arguments: (Route<dynamic> route) => false));
    // Navigator.pushAndRemoveUntil(
    //     context,
    //     MaterialPageRoute(builder: (context) => SelectRoleScreen()),
    //     (route) => false);
  }

  Future<void> _showEditKitchenDialog(context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('PERSONALIZED KITCHEN'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  height: 80.0,
                  width: 80.0,
                  child: CircleAvatar(
                    backgroundColor: kUploadBackgroundColor,
                    child: Icon(
                      Icons.add,
                      color: kPrimaryColor,
                    ),
                  ),
                ),
                SizedBox(height: 20.0),
                Text(
                  'ADD KITCHEN PHOTO',
                  style: kPrimaryLabelStyle,
                ),
                SizedBox(height: 20.0),
                TextField(
                  decoration: InputStyle.textFieldStyle(
                      labelTextStr: "Kitchen Name",
                      hintTextStr: "Kitchen Name"),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            FlatButton(
              child: Text(
                'CANCEL',
                style: TextStyle(color: kPrimaryColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            FlatButton(
              child: Text(
                'ADD',
                style: TextStyle(color: kPrimaryColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> _showAddKitchenDialog(context) async {
    final _formKey = GlobalKey<FormState>();
    String pickupAddress;
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('ADD PICKUP LOCATION'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 20.0),
                Form(
                  key: _formKey,
                  child: TextFormField(
                    validator: (value) {
                      if (value.isEmpty) {
                        return 'Please enter a pickup address';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      setState(() {
                        pickupAddress = value;
                      });
                    },
                    decoration: InputStyle.textFieldStyle(
                        labelTextStr: "Enter Pickup Address",
                        hintTextStr: "Enter Pickup Address"),
                  ),
                ),
              ],
            ),
          ),
          actions: <Widget>[
            FlatButton(
              child: Text(
                'CANCEL',
                style: TextStyle(color: kPrimaryColor),
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            FlatButton(
              child: Text(
                'ADD',
                style: TextStyle(color: kPrimaryColor),
              ),
              onPressed: () async {
                if (_formKey.currentState.validate()) {
                  _formKey.currentState.save();
                  Navigator.of(context).pop();
                  // bool addAddress = await _addPickUpLocation(pickupAddress);
                  // if (addAddress == true) {
                  //   _getUserData();
                  // }
                }
              },
            ),
          ],
        );
      },
    );
  }

  // Future<bool> _addPickUpLocation(String address) async {
  //   setState(() => _loading = true);
  //   List<Address> addresses = _userData.addresses ?? [];
  //   String chefId = _userData.userId;
  //
  //   var latLongFromAddress =
  //       await LocationHelper().getLatLong(address: address);
  //
  //   if (latLongFromAddress != null) {
  //     var addressNo = addresses.length + 1;
  //
  //     String baseAddressId = _userData.addresses[0].addressId;
  //     String newAddressId =
  //         baseAddressId.substring(0, baseAddressId.length - 2) +
  //             addressNo.toString();
  //     Address newAddress = Address(
  //         addressId: newAddressId,
  //         address: address,
  //         pickupLocation: PickupLocation(
  //             lat: latLongFromAddress['Lat'],
  //             long: latLongFromAddress['Long']));
  //     addresses.add(newAddress);
  //     bool addAddresses = await UserAccount()
  //         .addPickUpAddress(addressList: addresses, userId: chefId);
  //     setState(() => _loading = false);
  //     addresses = [];
  //     //returns true or false
  //     return addAddresses;
  //   } else {
  //     setState(() => _loading = false);
  //     return false;
  //   }
  // }

  Future<bool> _addPickUpLocation(LocationResult addressData) async {
    setState(() => _loading = true);
    List<Address> addresses = _userData.addresses ?? [];
    String chefId = _userData.userId;

    if (addressData != null) {
      var addressNo = addresses.length + 1;
      String baseAddressId = _userData.addresses[0].addressId;
      String newAddressId =
          baseAddressId.substring(0, baseAddressId.length - 2) +
              addressNo.toString();
      Address newAddress = Address(
          addressId: newAddressId,
          address: addressData.address,
          pickupLocation: PickupLocation(
              lat: addressData.latLng.latitude.toString(),
              long: addressData.latLng.longitude.toString()));
      addresses.add(newAddress);
      bool addAddresses = await UserAccount()
          .addPickUpAddress(addressList: addresses, userId: chefId);
      setState(() => _loading = false);
      addresses = [];
      //returns true or false
      return addAddresses;
    } else {
      setState(() => _loading = false);
      return false;
    }
  }

  _openEmail() async {
    const url = 'mailto:support@fac1world.com?subject=Contact From FOOD APP';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 20.0),
                color: kPrimaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      Container(
                        width: 90,
                        height: 90,
                        child: CircleAvatar(
                          backgroundColor: Colors.black12,
                          backgroundImage: _profileImageUrl != null
                              ? CachedNetworkImageProvider(_profileImageUrl)
                              : AssetImage('assets/images/chef_avatar.jpg'),
                        ),
                      ),
                      SizedBox(width: 10.0),
                      //Name & Button
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //Name
                          Text(
                            _userData != null
                                ? _userData.fullName
                                : 'loading...',
                            style: TextStyle(
                                fontFamily: 'Calibre',
                                fontWeight: FontWeight.w500,
                                color: Colors.white,
                                fontSize: 22.0),
                          ),
                          SizedBox(height: 5.0),
                          //Button
                          InkWell(
                            onTap: () async {
                              // await _getUserData();
                              bool updateUser = await Navigator.push((context),
                                  CupertinoPageRoute(builder: (context) {
                                return ChefEditProfileScreen(
                                  userData: _userData,
                                );
                              }));
                              if (updateUser == true) {
                                _getUserData();
                              }
                            },
                            child: Row(
                              children: [
                                Text(
                                  'EDIT PROFILE',
                                  style: TextStyle(
                                    fontSize: 15.0,
                                    letterSpacing: 1.0,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(width: 5.0),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: 12.0,
                                  color: Colors.white,
                                )
                              ],
                            ),
                          )
                        ],
                      )
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              CustomCard(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'PICKUP LOCATIONS',
                            style: kDashboardHeadingTextStyle,
                          ),
                          Spacer(),
                          Container(
                            width: 30.0,
                            height: 30.0,
                            child: InkWell(
                              onTap: () async {
                                // _showAddKitchenDialog(context);
                                LocationResult result =
                                    await showLocationPicker(
                                        context, kGoogleApiKey);

                                bool addAddress =
                                    await _addPickUpLocation(result);
                                if (addAddress == true) {
                                  _getUserData();
                                }
                              },
                              child: Icon(Icons.add),
                            ),
                          )
                        ],
                      ),
                      SizedBox(height: 10.0),
                      Column(
                        children: _userData != null
                            ? List.generate(_userData.addresses.length,
                                (index) {
                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.only(bottom: 5.0),
                                          child: Icon(Icons.location_on),
                                        ),
                                        SizedBox(width: 5.0),
                                        Expanded(
                                          child: Text(
                                            _userData.addresses[index].address,
                                            style: kPrimaryLabelStyle,
                                          ),
                                        )
                                      ],
                                    ),
                                    Divider(),
                                  ],
                                );
                              })
                            : [],
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                  child: Column(
                    children: [
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return ChefInvitedMembersPage();
                          }));
                        },
                        text: 'Members',
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Share.share(
                              'FAC App is a medium for connecting Home Chefs with their local community to serve homemade food.\n\nInstall and enjoy FAC referral program:\nhttps://play.google.com/store/apps/details?id=com.fac1world.foodapp\n\nReferral Code: ${_userData.referralCode}');
                        },
                        text: 'Send Invitation',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      // OptionTextLink(
                      //   onPressed: () {},
                      //   text: 'Notifications',
                      // ),
                      OptionTextLink(
                        onPressed: () {
                          // Navigator.push((context),
                          //     CupertinoPageRoute(builder: (context) {
                          //   return ContactUsPage();
                          // }));
                          _openEmail();
                        },
                        text: 'Contact Us',
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return TermsAndConditions();
                          }));
                        },
                        text: 'Term’s & Conditions',
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return PrivacyPolicy();
                          }));
                        },
                        text: 'Privacy Policy',
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return HelpScreen();
                          }));
                        },
                        text: 'Help',
                      ),
                      OptionTextLink(
                        onPressed: () {
                          _logOut(context);
                        },
                        text: 'Log out',
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 40.0),
            ],
          ),
        ),
      ),
    );
  }
}
