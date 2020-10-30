import 'package:flutter/material.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/components/kitchen_card.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/joined_chefs_provider.dart';
import 'package:foodapp_master/screens/customer/kitchen_search.dart';
import 'package:foodapp_master/services/all_chef.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:strings/strings.dart';
import 'package:toast/toast.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

class CustomerFavKitchenScreen extends StatefulWidget {
  @override
  _CustomerFavKitchenScreenState createState() =>
      _CustomerFavKitchenScreenState();
}

class _CustomerFavKitchenScreenState extends State<CustomerFavKitchenScreen> {
  bool _loading = false;
  Map _userData;

  @override
  void initState() {
    super.initState();
    if (mounted) {
      // _getJoinedProviders();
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
      context.read<JoinedChefsProvider>().getJoinedProviders();
      return true;
    } else {
      setState(() => _loading = false);
      Toast.show("Something went wrong, please try again".tr(), context,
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

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final JoinedChefsProvider joinedChefsProvider =
        context.watch<JoinedChefsProvider>();
    final List<Map> filteredChefs =
        context.watch<JoinedChefsProvider>().filteredChefs;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Fav Kitchens',
          style: kWhiteText,
        ).tr(),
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
                ).tr(),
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
            SizedBox(height: 10.0),
            DishSearchHeader(
              onSearch: (value) {
                joinedChefsProvider.searchJoinedChefs(value);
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
                    ).tr(),
                    Text(
                      'Your handpicked chefs',
                      style: TextStyle(
                          fontSize: screenSize.width * 0.045,
                          fontFamily: 'Calibre',
                          fontWeight: FontWeight.w500,
                          color: Color.fromRGBO(147, 159, 174, 1)),
                    ).tr(),
                    SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
            filteredChefs != null
                ? Expanded(
                    child: filteredChefs.length > 0
                        ? Padding(
                            padding:
                                const EdgeInsets.only(left: 20.0, right: 20.0),
                            child: ListView.builder(
                                itemCount: filteredChefs.length,
                                itemBuilder: (context, index) {
                                  return Column(
                                    children: [
                                      KitchenCard(
                                        name: camelize(
                                            filteredChefs[index]['fullName']),
                                        location: filteredChefs[index]
                                            ['address'],
                                        chefId: filteredChefs[index]['userId'],
                                        chefPhone: filteredChefs[index]
                                            ['phoneNumber'],
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 5.0),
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
                                  ).tr()
                                ],
                              ),
                            ),
                          ),
                  )
                : CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}
