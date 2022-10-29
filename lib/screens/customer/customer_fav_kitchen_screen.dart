import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:foodapp/screens/login_screen.dart';
import 'package:logger/logger.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:stringr/stringr.dart';

import '../../components/custom_dialog_box.dart';
import '../../components/dish_search_header.dart';
import '../../components/kitchen_card.dart';
import '../../providers/joined_chefs_provider.dart';
import '../../services/all_chef.dart';
import '../../services/user_account.dart';
import '../../services/user_data.dart';
import '../../utilities/constants.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import '../select_role_screen/select_role_functions.dart';
import 'kitchen_search.dart';

class CustomerFavKitchenScreen extends StatefulWidget {
  const CustomerFavKitchenScreen({super.key});

  @override
  State<CustomerFavKitchenScreen> createState() =>
      _CustomerFavKitchenScreenState();
}

class _CustomerFavKitchenScreenState extends State<CustomerFavKitchenScreen> {
  bool _loading = false;
  late Map _userData;
  bool customerLoggedIn  = false;

  @override
  void initState() {
    customerLoggedIn = isCustomerLoggedIn();
    Logger().e("print customerLoggedIn Value $customerLoggedIn");
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if(customerLoggedIn == false){
        showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
      }
    });
    super.initState();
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
      Fluttertoast.showToast(
          msg: "Something went wrong, please try again".tr(),
          toastLength: Toast.LENGTH_LONG,
          gravity: ToastGravity.BOTTOM);
      return false;
    }
  }

  Future<void> _getUserData() async {
    setState(() => _loading = true);
    String? getCurrentUserPhone = PreferenceUtils.getString('customerPhone');
    if (getCurrentUserPhone != null) {
      var userDetails =
          await UserData().getCustomerData(phoneNumber: getCurrentUserPhone);

      if (userDetails != null) {
        setState(() {
          _userData = userDetails['User'];
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final JoinedChefsProvider joinedChefsProvider =
        context.watch<JoinedChefsProvider>();
    final List<Map>? filteredChefs =
        context.watch<JoinedChefsProvider>().filteredChefs;
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Fav Kitchens').tr(),
        actions: [
          GestureDetector(
            onTap: () {
              if(customerLoggedIn){
                searchAllChefs();
              }else{
                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
              }
            },
            child: Row(
              children: [
                Text(
                  'ADD',
                  style: theme.textTheme.bodyText1!.copyWith(
                      color: Colors.white, fontWeight: FontWeight.w400),
                ).tr(),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              if(customerLoggedIn){
                searchAllChefs();
              }else{
                showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
              }
            },
          ),
        ],
      ),
      body: (customerLoggedIn) ? ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            const SizedBox(height: 10.0),
            SearchHeader(
              onSearch: (value) {
                joinedChefsProvider.searchJoinedChefs(value);
              },
            ),
            Padding(
              padding: const EdgeInsets.only(
                  left: 20.0, top: 20.0, bottom: 20.0, right: 20.0),
              child: SizedBox(
                width: double.infinity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'My Favourite Kitchens',
                      style: theme.textTheme.headline2,
                    ).tr(),
                    Text(
                      'Your handpicked chefs',
                      style: theme.textTheme.subtitle2,
                    ).tr(),
                    const SizedBox(height: 20.0),
                  ],
                ),
              ),
            ),
            filteredChefs != null
                ? Expanded(
                    child: filteredChefs.isNotEmpty
                        ? Padding(
                            padding:
                                const EdgeInsets.only(left: 20.0, right: 20.0),
                            child: ListView.separated(
                                separatorBuilder: (context, index) =>
                                    const Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 5.0),
                                      child: Divider(),
                                    ),
                                itemCount: filteredChefs.length,
                                itemBuilder: (context, index) {
                                  return KitchenCard(
                                    name: filteredChefs[index]['fullName']
                                        .toString()
                                        .camelCase(),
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
                                    Icons.restaurant_menu,
                                    color: Colors.black12,
                                    size: screenSize.width * 0.25,
                                  ),
                                  Text(
                                    'No Chefs Added',
                                    style: theme.textTheme.headline3!
                                        .copyWith(color: kLightColor),
                                  ).tr()
                                ],
                              ),
                            ),
                          ),
                  )
                : const Center(child: CircularProgressIndicator()),
          ],
        ),
      ) : Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Image.asset("assets/images/login_required.jpg"),
            ),
            const SizedBox(height: 20,),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text("PLease login to continue the favourite chefs tab requires you to login"),
            ),
          ],
        ),
      )
    );
  }
}
