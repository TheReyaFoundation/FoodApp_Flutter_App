import 'package:flutter/material.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/customer/kitchen_search.dart';
import 'package:foodapp_master/services/all_chef.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';

import 'kitchen_screen.dart';

class CustomerFavKitchenScreen extends StatefulWidget {
  @override
  _CustomerFavKitchenScreenState createState() =>
      _CustomerFavKitchenScreenState();
}

class _CustomerFavKitchenScreenState extends State<CustomerFavKitchenScreen> {
  bool _loading = false;
  Map _userData;
  List<Map> chefs = [];
  List<Map> filteredChefs = [];

  @override
  void initState() {
    super.initState();
    if (mounted) {
      _getJoinedProviders();
    }
  }

  void searchAllChefs() async {
    setState(() {
      _loading = true;
    });
    var chefList = await AllChef().getChefs();
    setState(() {
      _loading = false;
    });
    await _getUserData();
    var chefId = await showSearch(
        context: context,
        delegate: KitchenSearch(chefs: chefList, userData: _userData));
    if (chefId != null) {
      _joinChef(chefId);
    }
  }

  Future<bool> _joinChef(String chefId) async {
    setState(() {
      _loading = true;
    });
    bool joinProvider = await UserAccount().joinProvider(chefId);
    if (joinProvider) {
      setState(() => _loading = false);
      _getJoinedProviders();
      print('joined');
      return true;
    } else {
      setState(() => _loading = false);
      Toast.show("Something went wrong, please try again", context,
          duration: Toast.LENGTH_LONG, gravity: Toast.BOTTOM);
      return false;
    }
  }

  Future<void> _getUserData() async {
    setState(() => _loading = true);
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String getCurrentUserPhone = prefs.getString('customerPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

    if (userDetails != null) {
      setState(() {
        _userData = userDetails['User'];
        _loading = false;
      });
    }
  }

  void _getJoinedProviders() async {
    setState(() {
      _loading = true;
      chefs = [];
      filteredChefs = [];
    });
    SharedPreferences prefs = await SharedPreferences.getInstance();

    String getCurrentUserPhone = prefs.getString('customerPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

    if (userDetails != null) {
      List joinedProviderIds = userDetails['User']['joinedProviderIds'];
      if (joinedProviderIds != []) {
        for (var providerId in joinedProviderIds) {
          Map userData = await UserData().getChefWithId(providerId);
          if (userData != null) {
            setState(() {
              chefs.add(userData['User']);
              filteredChefs.add(userData['User']);
            });
          }
        }
      }
      setState(() => _loading = false);
    } else {
      setState(() => _loading = false);
    }
  }

  void _searchDish(String value) {
    if (value.isNotEmpty) {
      List<Map> newList = chefs
          .where((Map element) =>
              element['fullName'].toLowerCase().contains(value.toLowerCase()))
          .toList();
      setState(() {
        filteredChefs = newList;
      });
    } else {
      setState(() {
        filteredChefs = chefs;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Fav Kitchens',
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
        actions: [
          GestureDetector(
            onTap: () {
              searchAllChefs();
            },
            child: Row(
              children: [
                Text(
                  'ADD',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.add),
            onPressed: () async {
              searchAllChefs();
            },
          ),
        ],
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            // DishSearchHeader(
            //   text: 'ADD',
            //   onSearch: (value) {},
            //   icon: Icons.add,
            //   onTap: () async {
            //     setState(() {
            //       _loading = true;
            //     });
            //     var chefList = await AllChef().getChefs();
            //     setState(() {
            //       _loading = false;
            //     });
            //     var isLocationSelected = showSearch(
            //         context: context, delegate: KitchenSearch(chefs: chefList));
            //   },
            // ),
            SizedBox(height: 10.0),
            DishSearchHeader(
              onSearch: (value) {
                _searchDish(value);
              },
            ),

            Padding(
              padding: EdgeInsets.only(
                  left: 20.0, top: 20.0, bottom: 20.0, right: 20.0),
              child: Container(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Favourite Kitchens',
                      style: TextStyle(
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500,
                        fontSize: screenSize.width * 0.05,
                      ),
                    ),
                    Text(
                      'Your handpicked chefs',
                      style: TextStyle(
                          fontSize: screenSize.width * 0.045,
                          fontFamily: 'Calibre',
                          fontWeight: FontWeight.w500,
                          color: Color.fromRGBO(147, 159, 174, 1)),
                    ),
                    SizedBox(height: 20.0),
                    // KitchenCard(),

                    // Padding(
                    //   padding: EdgeInsets.symmetric(vertical: 5.0),
                    //   child: Divider(),
                    // ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: filteredChefs.length > 0
                  ? Padding(
                      padding: const EdgeInsets.only(left: 20.0, right: 20.0),
                      child: ListView.builder(
                          itemCount: filteredChefs.length,
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                KitchenCard(
                                  name: filteredChefs[index]['fullName'],
                                  location: filteredChefs[index]['address'],
                                  chefId: filteredChefs[index]['userId'],
                                  chefPhone: filteredChefs[index]
                                      ['phoneNumber'],
                                ),
                                Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 5.0),
                                  child: Divider(),
                                )
                              ],
                            );
                          }),
                    )
                  : Center(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 50.0),
                        child: Column(
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              color: Colors.black12,
                              size: 100.0,
                            ),
                            Text(
                              'No Chefs Added',
                              style: kSecondaryLabelStyle,
                            )
                          ],
                        ),
                      ),
                    ),
            )
          ],
        ),
      ),
    );
  }
}

class KitchenCard extends StatelessWidget {
  const KitchenCard({
    @required this.name,
    @required this.location,
    @required this.chefId,
    @required this.chefPhone,
    Key key,
  }) : super(key: key);

  final String name;
  final String location;
  final String chefId;
  final String chefPhone;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 70.0,
          height: 70.0,
          child: CircleAvatar(
            backgroundImage: AssetImage('assets/images/chef_avatar.jpg'),
          ),
        ),
        SizedBox(width: 15.0),
        Expanded(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${name.substring(0, 1).toUpperCase() + name.substring(1, name.length)}\'s Kitchen',
                    style: kDishTitleTextStyle,
                  ),
                  // Text(
                  //   '$location',
                  //   overflow: TextOverflow.ellipsis,
                  //   style: kCustomerSmallHighlightTextStyle,
                  // ),
                  // Text(
                  //   'Mughlai, Chinese, Italian',
                  //   style: kSecondaryLabelStyle,
                  // ),

                  // Row(
                  //   children: [
                  //     DishRatingIconText(),
                  //     Spacer(),
                  //     IconButton(
                  //       onPressed: () {
                  //         Navigator.push(
                  //             context,
                  //             MaterialPageRoute(
                  //                 builder: (context) => KitchenScreen()));
                  //       },
                  //       icon: Icon(
                  //         Icons.arrow_forward,
                  //         color: kCustomerPrimaryColor,
                  //       ),
                  //     )
                  //   ],
                  // )
                ],
              ),
              Spacer(),
              Column(
                children: [
                  IconButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => KitchenScreen(
                                    chefId: chefId,
                                    chefPhone: chefPhone,
                                  )));
                    },
                    icon: Icon(
                      Icons.arrow_forward,
                      color: kCustomerPrimaryColor,
                    ),
                  )
                ],
              )
            ],
          ),
        )
      ],
    );
  }
}
