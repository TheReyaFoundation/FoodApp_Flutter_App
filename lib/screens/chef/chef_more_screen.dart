import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/components/custom_card.dart';
import 'package:foodapp_master/components/language_dropdown.dart';
import 'package:foodapp_master/components/option_text_link.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/chef/chef_edit_profile_screen.dart';
import 'package:foodapp_master/screens/chef/chef_invited_members_page.dart';
import 'package:foodapp_master/screens/onboarding.dart';
import 'package:foodapp_master/screens/onboarding_help.dart';
import 'package:foodapp_master/screens/privacy_policy.dart';
import 'file:///C:/Users/Jayant%20Dhingra/Desktop/grevity/nexgen/FoodApp_Flutter_App/lib/screens/select_role_screen/select_role_screen.dart';
import 'package:foodapp_master/screens/terms_and_conditions.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:share/share.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_map_location_picker/google_map_location_picker.dart';
import 'package:strings/strings.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';

import '../help_screen.dart';

class ChefMoreScreen extends StatefulWidget {
  @override
  _ChefMoreScreenState createState() => _ChefMoreScreenState();
}

class _ChefMoreScreenState extends State<ChefMoreScreen> {
  bool _disposed = false;
  bool _loading = false;
  User _userData;
  String _profileImageUrl;
  String _address;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  void _getUserData() async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    String getCurrentUserPhone = await UserData().getCurrentUserPhone();
    var userDetails =
        await UserData().getChefData(phoneNumber: getCurrentUserPhone);
    if (userDetails != null) {
      if (!_disposed) {
        setState(() {
          _userData = userDetails.user;
          _loading = false;
        });
      }
      _getImageUrl();
    }
  }

  void _getImageUrl() async {
    if (_userData != null) {
      if (_userData.profileImage != '') {
        print(_userData.profileImage);
        ProvideImage provideImage = ProvideImage();
        String url = await provideImage.getImageUrl(_userData.profileImage);
        if (!_disposed) {
          setState(() {
            _profileImageUrl = url;
          });
        }
      } else {
        if (!_disposed) {
          setState(() {
            _profileImageUrl = null;
          });
        }
      }
    }
  }

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('userPhone', null);
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SelectRoleScreen()),
        (route) => false);
  }

  Future<bool> _addPickUpLocation(
      LocationResult addressData, String address) async {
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
          address: address,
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
    final Uri params = Uri(
      scheme: 'mailto',
      path: 'support@fac1world.com',
      query:
          'subject=Contact From FOOD APP', //&body=App Version 3.23', //add subject and body here
    );
    var url = params.toString();
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showAddressConfirmDialog(context, LocationResult addressData) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return ConfirmAddressDialogue(
          addressData: addressData,
          userData: _userData,
          onUpdated: (value, address) async {
            if (value == true) {
              bool addAddress = await _addPickUpLocation(addressData, address);
              if (addAddress == true) {
                _getUserData();
              }
            }
          },
        );
      },
    );
  }

  void _launchFaq() async {
    const url = 'https://fac1world.com/faq.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchPrivacyPolicy() async {
    const url = 'https://fac1world.com/privacy-policy.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _launchTerms() async {
    const url = 'https://fac1world.com/terms-and-conditions.html';
    if (await canLaunch(url)) {
      await launch(url, forceWebView: true, enableJavaScript: true);
    } else {
      throw 'Could not launch $url';
    }
  }

  Future<void> _logoutConfirmDialog(context) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Press logout to proceed').tr(),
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
            TextButton(
              child: Text('Logout').tr(),
              onPressed: () {
                Navigator.of(context).pop();
                _logOut(context);
              },
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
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
                              : AssetImage(
                                  'assets/images/chef_placeholder.png'),
                        ),
                      ),
                      SizedBox(width: 10.0),
                      //Name & Button
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //Name
                          _userData != null
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      camelize(_userData.fullName),
                                      style: TextStyle(
                                          fontFamily: 'Calibre',
                                          fontWeight: FontWeight.w500,
                                          color: Colors.white,
                                          fontSize: 22.0),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          camelize(_userData.phoneNumber),
                                          style: TextStyle(
                                              fontFamily: 'Calibre',
                                              fontWeight: FontWeight.w500,
                                              color: Colors.white,
                                              fontSize: 14.0),
                                        ),
                                        SizedBox(width: 10.0),
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              bottom: 5.0),
                                          child: SmallChip(
                                            color:
                                                _userData.userStatus == 'Active'
                                                    ? Colors.green
                                                    : Colors.grey,
                                            label:
                                                _userData.userStatus.toString(),
                                          ),
                                        )
                                      ],
                                    ),
                                  ],
                                )
                              : SpinKitThreeBounce(
                                  color: Colors.white,
                                  size: 30.0,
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
                                  'EDIT PROFILE'.tr(),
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
                            'PICKUP LOCATIONS'.tr(),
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
                                if (result != null) {
                                  _showAddressConfirmDialog(context, result);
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
                        text: 'My Clients'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Share.share(
                              'FAC App is a medium for connecting Home Chefs with their local community to serve homemade food.\n\nInstall and enjoy FAC referral program:\n\nAndroid Play Store\nhttps://play.google.com/store/apps/details?id=com.fac1world.foodapp\n\nIOS App Store\nhttps://apps.apple.com/app/fac-kitchen-food-app/id1532452418\n\nReferral Code: ${_userData.referralCode}');
                        },
                        text: 'Refer & Earn'.tr(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Referral Code',
                            style: kOptionLinkTextStyle,
                          ),
                          // Spacer(),
                          InkWell(
                            onTap: () {
                              Share.share('${_userData.referralCode}');
                            },
                            onLongPress: () {
                              Clipboard.setData(new ClipboardData(
                                      text: _userData.referralCode ?? ''))
                                  .then((_) {
                                Scaffold.of(context).showSnackBar(SnackBar(
                                    content: Text(
                                        "Referral code was copied to clipboard")));
                              });
                            },
                            child: _userData != null
                                ? Chip(
                                    label: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        '${_userData.referralCode.toString()}',
                                        style: kPrimaryLabelStyle,
                                      ),
                                    ),
                                  )
                                : SpinKitThreeBounce(
                                    color: kCustomerPrimaryColor,
                                    size: 30.0,
                                  ),
                          ),
                        ],
                      ),
                      // OptionTextLink(
                      //   onPressed: () {
                      //     Navigator.push((context),
                      //         CupertinoPageRoute(builder: (context) {
                      //       return CustomerReferralEarningScreen();
                      //     }));
                      //   },
                      //   text: 'My Referral',
                      // ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                  child: Row(
                    children: [
                      Text(
                        'Language',
                        style: kOptionLinkTextStyle,
                      ).tr(),
                      Spacer(),
                      LanguageDropdown(
                        textColor: Colors.black,
                        dropdownColor: Colors.white,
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
                        text: 'Contact Us'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: _launchTerms,
                        text: 'Terms & Conditions'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: _launchPrivacyPolicy,
                        text: 'Privacy Policy'.tr(),
                      ),
                      // OptionTextLink(
                      //   onPressed: () {
                      //     Navigator.push((context),
                      //         CupertinoPageRoute(builder: (context) {
                      //       return HelpScreen();
                      //     }));
                      //   },
                      //   text: 'FAQs'.tr(),
                      // ),
                      OptionTextLink(
                        onPressed: _launchFaq,
                        text: 'FAQs'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return OnBoardingHelp();
                          }));
                        },
                        text: 'Help'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: () {
                          _logoutConfirmDialog(context);
                        },
                        text: 'Log out'.tr(),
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

class ConfirmAddressDialogue extends StatefulWidget {
  final LocationResult addressData;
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
