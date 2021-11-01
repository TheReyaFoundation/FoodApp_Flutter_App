import 'package:flutter/material.dart';
import 'package:cricview/components/dish_search_header.dart';
import 'package:cricview/components/kitchen_card.dart';
import 'package:cricview/providers/joined_chefs_provider.dart';
import 'package:cricview/services/all_chef.dart';
import 'package:cricview/services/user_account.dart';
import 'package:cricview/services/user_data.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:strings/strings.dart';
import 'package:toast/toast.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
// import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cricview/utilities/size_config.dart';

import 'kitchen_search.dart';

class CustomerFavKitchenScreen extends StatefulWidget {
  @override
  _CustomerFavKitchenScreenState createState() =>
      _CustomerFavKitchenScreenState();
}

class _CustomerFavKitchenScreenState extends State<CustomerFavKitchenScreen> {
  bool _loading = false;
  Map _userData;

  void searchAllChefs() async {
    setState(() {
      _loading = true;
    });
    var chefList = await AllChef().getAllSuppliers();
    if (this.mounted)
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
    String getCurrentUserPhone = PreferenceUtils.getString('customerPhone');
    var userDetails =
        await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

    if (userDetails != null) {
      setState(() {
        _userData = userDetails['User'];
        _loading = false;
      });
    }
  }

  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "buyer_supplier_screen");
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final JoinedChefsProvider joinedChefsProvider =
        context.watch<JoinedChefsProvider>();
    final List<Map> filteredChefs =
        context.watch<JoinedChefsProvider>().filteredChefs;
    SizeConfig().init(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('My Suppliers').tr(),
        actions: [
          GestureDetector(
            onTap: () {
              searchAllChefs();
            },
            child: Row(
              children: [
                Text(
                  'ADD',
                  style: theme.textTheme.bodyText1.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w400),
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
            SearchHeader(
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
                      'My Favourite Suppliers',
                      style: theme.textTheme.headline2,
                    ).tr(),
                    Text(
                      'Your handpicked suppliers',
                      style: theme.textTheme.subtitle2,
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
                            child: ListView.separated(
                                separatorBuilder: (context, index) => Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 5.0),
                                      child: Divider(),
                                    ),
                                itemCount: filteredChefs.length,
                                itemBuilder: (context, index) {
                                  return KitchenCard(
                                    name: camelize(
                                        filteredChefs[index]['fullName']),
                                    location: filteredChefs[index]['address'],
                                    chefId: filteredChefs[index]['userId'],
                                    chefPhone: filteredChefs[index]
                                        ['phoneNumber'],
                                  );
                                }),
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.only(top: 50.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.assignment_ind,
                                    color: Colors.black12,
                                    size: screenSize.width * 0.25,
                                  ),
                                  Text(
                                    'No Suppliers Added',
                                    style: theme.textTheme.headline3
                                        .copyWith(color: kLightColor),
                                  ).tr()
                                ],
                              ),
                            ),
                          ),
                  )
                : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Spacer(),
                SizedBox(
                  height:
                  SizeConfig.blockSizeVertical *
                      10,
                ),
                loadingWidget(),
                // Spacer(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
