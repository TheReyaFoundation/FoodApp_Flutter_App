import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_map_location_picker_flutter/google_map_location_picker_flutter.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stringr/stringr.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../components/custom_card.dart';
import '../../../components/language_dropdown.dart';
import '../../../components/option_text_link.dart';
import '../../../components/small_chip.dart';
import '../../../models/user_model.dart';
import '../../../services/provide_image.dart';
import '../../../services/user_account.dart';
import '../../../services/user_data.dart';
import '../../../utilities/constants.dart';
import '../../onboarding_help.dart';
import '../../select_role_screen/select_role_screen.dart';
import '../chef_invited_members_page.dart';
import '../update_screens/chef_edit_profile_screen.dart';
import 'components/confirm_address_dialogue.dart';

class ChefMoreScreen extends StatefulWidget {
  const ChefMoreScreen({super.key});

  @override
  State<ChefMoreScreen> createState() => _ChefMoreScreenState();
}

class _ChefMoreScreenState extends State<ChefMoreScreen> {
  bool _disposed = false;
  bool _loading = false;
  User _userData = User(
      phoneNumber: '',
      userType: '',
      pincode: '',
      documentType: '',
      otpValue: '',
      ifscCode: '',
      bankname: '',
      createdAt: DateTime.now(),
      address: '',
      referralCode: '',
      fullName: '',
      email: '',
      country: '',
      accountNumber: '',
      profileImage: '',
      videos: [],
      requestType: '',
      userId: '',
      appId: '',
      userStatus: '',
      document: '',
      type: '',
      street: '',
      addresses: [],
      state: '',
      joinedConsumerIds: [],
      joinedProviderIds: [],
      currency: '',
      banks: [],
      userState: '');
  String? _profileImageUrl;
  final String _address = '';

  @override
  void initState() {
    _getUserData();
    super.initState();
  }

  void _getUserData() async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    String? getCurrentUserPhone = await UserData().getCurrentUserPhone();
    if (getCurrentUserPhone != null) {
      var userDetails =
          await UserData().getChefData(phoneNumber: getCurrentUserPhone);
      if (userDetails != null) {
        _userData = userDetails.user;
        if (!_disposed) {
          setState(() {
            _userData = userDetails.user;
            _loading = false;
          });
        }
        _getImageUrl();
      }
    }
  }

  void _getImageUrl() async {
    if (_userData.profileImage != '') {
      // // // print(_userData.profileImage);
      ProvideImage provideImage = ProvideImage();
      String? url = await provideImage.getImageUrl(_userData.profileImage);
      if (!_disposed) {
        setState(() {
          if (url != null) {
            _profileImageUrl = url;
          }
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

  void _logOut(context) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.remove('userPhone');
    Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => SelectRoleScreen()),
        (route) => false);
  }

  Future<bool> _addPickUpLocation(
      AddressResult? addressData, String address) async {
    setState(() => _loading = true);
    List<Address> addresses = _userData.addresses;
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
              lat: addressData.latlng.latitude.toString(),
              long: addressData.latlng.longitude.toString()));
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
      query: 'subject=Contact From FOOD APP',
    );
    var url = params.toString();
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not launch $url';
    }
  }

  void _showAddressConfirmDialog(context, AddressResult addressData) async {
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
      barrierDismissible: false, //// user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Press logout to proceed').tr(),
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
            TextButton(
              child: const Text('Logout').tr(),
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
    final theme = Theme.of(context);
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20.0, 40.0, 20.0, 20.0),
                color: kChefPrimaryColor,
                child: SafeArea(
                  child: Row(
                    children: [
                      SizedBox(
                        width: 90,
                        height: 90,
                        child: CircleAvatar(
                          backgroundColor: Colors.black12,
                          backgroundImage: _profileImageUrl != null
                              ? CachedNetworkImageProvider(_profileImageUrl!)
                                  as ImageProvider
                              : const AssetImage(
                                  'assets/images/chef_placeholder.png'),
                        ),
                      ),
                      const SizedBox(width: 10.0),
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
                                      _userData.fullName.camelCase(),
                                      style: theme.textTheme.headline2!
                                          .copyWith(color: Colors.white),
                                    ),
                                    Row(
                                      children: [
                                        Text(
                                          _userData.phoneNumber.camelCase(),
                                          style: theme.textTheme.headline3!
                                              .copyWith(color: Colors.white),
                                        ),
                                        const SizedBox(width: 10.0),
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
                              : const SpinKitThreeBounce(
                                  color: Colors.white,
                                  size: 30.0,
                                ),
                          const SizedBox(height: 5.0),
                          //Button
                          InkWell(
                            onTap: () async {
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
                                  style: theme.textTheme.headline3!.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w400),
                                ),
                                const SizedBox(width: 5.0),
                                const Icon(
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
              const SizedBox(height: 12.0),
              CustomCard(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'PICKUP LOCATIONS'.tr(),
                            style: theme.textTheme.bodyText1,
                          ),
                          const Spacer(),
                          SizedBox(
                            width: 30.0,
                            height: 30.0,
                            child: InkWell(
                              onTap: () async {
                                AddressResult result =
                                    await showGoogleMapLocationPicker(
                                  context: context,
                                  apiKey: kGoogleApiKey,
                                  language: 'en',
                                  pinWidget: const Icon(
                                    Icons.location_pin,
                                    color: Colors.red,
                                    size: 55,
                                  ),
                                  appBarTitle: 'Pick your address',
                                  searchHint: 'Search your address',
                                  addressTitle: 'Delivery Address',
                                  initialLocation: const LatLng(28, 77),
                                  confirmButtonText: 'Location confirmation',
                                  country: 'in',
                                  addressPlaceHolder: 'Move the map',
                                  confirmButtonColor: Colors.blue,
                                  pinColor: Colors.blue,
                                  confirmButtonTextColor: Colors.white,
                                );
                                // LocationResult? result =
                                //     await showLocationPicker(
                                //         context, kGoogleApiKey,
                                //         language: 'en');
                                if (result != null)
                                  _showAddressConfirmDialog(context, result);
                              },
                              child: const Icon(Icons.add),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(height: 10.0),
                      Column(
                        children: _userData != null
                            ? List.generate(_userData.addresses.length,
                                (index) {
                                return Column(
                                  children: [
                                    Row(
                                      children: [
                                        const Padding(
                                          padding: EdgeInsets.only(bottom: 5.0),
                                          child: Icon(Icons.location_on),
                                        ),
                                        const SizedBox(width: 5.0),
                                        Expanded(
                                          child: Text(
                                            _userData.addresses[index].address,
                                            style: theme.textTheme.headline3,
                                          ),
                                        )
                                      ],
                                    ),
                                    const Divider(),
                                  ],
                                );
                              })
                            : [],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                  child: Column(
                    children: [
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return const ChefInvitedMembersPage();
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
                            style: theme.textTheme.headline3,
                          ).tr(),
                          InkWell(
                            onTap: () {
                              Share.share(_userData.referralCode);
                            },
                            onLongPress: () {
                              Clipboard.setData(ClipboardData(
                                      text: _userData.referralCode))
                                  .then((_) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            "Referral code was copied to clipboard")));
                              });
                            },
                            child: _userData != null
                                ? Chip(
                                    label: Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text(
                                        _userData.referralCode.toString(),
                                        style: theme.textTheme.headline3,
                                      ),
                                    ),
                                  )
                                : SpinKitThreeBounce(
                                    color: theme.primaryColor,
                                    size: 30.0,
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 5.0),
                  child: Row(
                    children: [
                      Text(
                        'Language',
                        style: theme.textTheme.headline3,
                      ).tr(),
                      const Spacer(),
                      const LanguageDropdown(
                        textColor: Colors.black,
                        dropdownColor: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12.0),
              CustomCard(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20.0, vertical: 5.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      OptionTextLink(
                        onPressed: () {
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
                      OptionTextLink(
                        onPressed: _launchFaq,
                        text: 'FAQs'.tr(),
                      ),
                      OptionTextLink(
                        onPressed: () {
                          Navigator.push((context),
                              CupertinoPageRoute(builder: (context) {
                            return const OnBoardingHelp();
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
              const SizedBox(height: 40.0),
            ],
          ),
        ),
      ),
    );
  }
}
