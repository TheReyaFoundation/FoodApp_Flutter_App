import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/models/user_model.dart';
import 'package:cricview/screens/chef/chef_add_menu_item_screen.dart';
import 'package:cricview/screens/chef/dish_detail_screen/chef_dish_detail_screen.dart';
import 'package:cricview/components/small_button.dart';
import 'package:cricview/services/dish.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/screens/chef/my_kitchen_screen/components/menu_item_card.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:toast/toast.dart';
import 'package:cricview/providers/chef_data_provider.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:provider/provider.dart';
import 'package:cricview/providers/chef_data_provider.dart';

import '../chef_edit_dish_item_screen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ChefMyKitchenScreen extends StatefulWidget {
  @override
  _ChefMyKitchenScreenState createState() => _ChefMyKitchenScreenState();
}

class _ChefMyKitchenScreenState extends State<ChefMyKitchenScreen> {
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  bool _disposed = false;
  List<DishModel> _dishList = [];
  bool _loading = false;
  User _userData;

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "seller_products_screen");
    _fetchDishes();
    // var chefData = context.watch<ChefDataProvider>().chefData;
  }

  Future<String> getUserId() async {
    return PreferenceUtils.getString('userId');
  }

  //fetch active dishes
  void _fetchDishes() async {
    String userId = await getUserId();
    if (!_disposed) {
      setState(() => _loading = true);
    }
    List<DishModel> dishes = await Dish().dishList(userId: userId);
    if (dishes != null) {
      if (dishes.length > 0) {
        if (!_disposed) {
          setState(() {
            _dishList = dishes;
            _loading = false;
          });
        }
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        if (!_disposed) {
          setState(() => _loading = false);
        }
      }
    } else {
      if (!_disposed) {
        setState(() => _loading = false);
      }
    }
  }

  //delete dialog
  void _confirmDeleteDialog(context, DishModel item, int index) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(item.productName ?? ''),
            content: Text(
                'Are you sure you want to remove item from list'),
            actions: [
              FlatButton(
                child: Text(
                  'Cancel',
                  style: TextStyle(color: kChefPrimaryColor),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              FlatButton(
                child: Text(
                  'Remove',
                  style: TextStyle(color: kChefPrimaryColor),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  bool delete = await _deleteDish(item);
                  if (delete == true) {
                    setState(() {
                      _dishList.removeAt(index);
                    });
                  }
                },
              ),
            ],
          );
        });
  }

  //delete dish
  Future<bool> _deleteDish(item) async {
    setState(() => _loading = true);
    bool delete = await Dish().delete(item);
    setState(() => _loading = false);
    return delete;
  }

  //add new dish
  void _addDish() async {
    List<DishModel> addedDishes = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChefAddMenuItemScreen(),
      ),
    );
    if (addedDishes != null) {
      _fetchDishes();
    }
  }

  //update dish only if no order placed
  void _updateDish(int index) async {
    DishModel updatedDish = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChefEditItemScreen(
          itemData: _dishList[index],
        ),
      ),
    );
    if (updatedDish != null) {
      _fetchDishes();
    }
  }

  //empty screen to show if no data available
  Widget _buildEmptyDishScreen(ThemeData theme) {
    return Center(
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 54.0,
              backgroundImage:
                  AssetImage('assets/images/no_item.png'),
            ),
            SizedBox(height: 20),
            Text(
              'No Item added yet',
              style: theme.textTheme.headline3,
            ).tr(),
            SizedBox(height: 5),
            SmallButton(
              text: 'ADD ITEM'.tr(),
              onPressed: _addDish,
            )
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    super.dispose();
    _refreshController.dispose();
    _disposed = true;
  }
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    var chefData = context.watch<ChefDataProvider>().chefData;
    SizeConfig().init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Products',
        ).tr(),
        actions: [
          IconButton(
            onPressed: _addDish,
            icon: Icon(Icons.add),
          )
        ],
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Container(
          color: Colors.white,
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                margin: EdgeInsets.only(bottom: 5.0),
                padding: EdgeInsets.only(
                    top: 20.0, left: 20.0, bottom: 10.0, right: 10.0),
                child: Text(
                  'All Added Items',
                  style: theme.textTheme.headline2,
                ).tr(),
              ),
              Expanded(
                child: _dishList != null && _dishList.length > 0
                    ? ListView.builder(
                        key: UniqueKey(),
                        itemCount: _dishList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
                                child: MenuItemCard(
                                  onPressed: () async {
                                    bool isUpdated = await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            ChefDishDetailScreen(
                                          dishId: _dishList[index]
                                              .productOfferingId,
                                        ),
                                      ),
                                    );
                                    if (isUpdated == true) {
                                      _fetchDishes();
                                    }
                                  },
                                  dish: _dishList[index],
                                  // onPublishToggle: (value) async {
                                  //   if (chefData != null &&
                                  //       chefData['userStatus'] == 'Active') {
                                  //     setState(() {
                                  //       _loading = true;
                                  //     });
                                  //     bool isUpdated = await Dish()
                                  //         .togglePublish(
                                  //             dish: _dishList[index]);
                                  //     if (isUpdated) {
                                  //       setState(() {
                                  //         _loading = false;
                                  //       });
                                  //       _fetchDishes();
                                  //     }
                                  //   } else {
                                  //     Toast.show(
                                  //         'Your account is pending for approval',
                                  //         context,
                                  //         duration: Toast.LENGTH_LONG);
                                  //   }
                                  // },
                                  onUpdate: () {
                                    _updateDish(index);
                                  },
                                  onDelete: () {
                                    _confirmDeleteDialog(
                                        context, _dishList[index], index);
                                  },
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.0),
                                child: Divider(),
                              )
                            ],
                          );
                        },
                      )
                    : _buildEmptyDishScreen(theme),
              ),
              SizedBox(height: 30.0)
            ],
          ),
        ),
      ),
    );
  }
}
