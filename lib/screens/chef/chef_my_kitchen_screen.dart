import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/app_bar_white.dart';
import 'package:foodapp_master/components/top-app-bar.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/screens/chef/chef_add_menu_item_screen.dart';
import 'package:foodapp_master/screens/chef/chef_dish_detail_screen.dart';
import 'package:foodapp_master/screens/chef/chef_my_kitchen_empty_page.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/components/menu_item_card.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toast/toast.dart';

import 'chef_edit_dish_item_screen.dart';

class ChefMyKitchenScreen extends StatefulWidget {
  @override
  _ChefMyKitchenScreenState createState() => _ChefMyKitchenScreenState();
}

class _ChefMyKitchenScreenState extends State<ChefMyKitchenScreen> {
  List<DishModel> _dishList = [];
  bool _loading = false;
  User _userData;

  @override
  void initState() {
    super.initState();
    _fetchDishes();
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
  }

  Future<String> getUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('userId');
  }

  void _fetchDishes() async {
    print('fetching dishes');
    _getUserData();
    String userId = await getUserId();
    setState(() => _loading = true);
    List<DishModel> dishes = await Dish().dishList(userId: userId);
    if (dishes != null) {
      if (dishes.length > 0) {
        setState(() {
          _dishList = dishes;
          _loading = false;
        });
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        setState(() => _loading = false);
      }
    } else {
      setState(() => _loading = false);
    }
  }

  void _confirmDeleteDialog(context, DishModel item, int index) {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(item.productName ?? ''),
            content: Text(
                'Are you sure you want to remove dish from today\'s menu list'),
            actions: [
              FlatButton(
                child: Text(
                  'Cancel',
                  style: TextStyle(color: kPrimaryColor),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              FlatButton(
                child: Text(
                  'Remove',
                  style: TextStyle(color: kPrimaryColor),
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

  Future<bool> _deleteDish(item) async {
    setState(() => _loading = true);
    bool delete = await Dish().delete(item);
    setState(() => _loading = false);
    return delete;
  }

  void _addDish() async {
    List<DishModel> addedDishes = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChefAddMenuItemScreen(),
      ),
    );
    if (addedDishes != null) {
      // setState(() {
      //   _dishList = addedDishes + _dishList;
      // });
      _fetchDishes();
    }
  }

  void _updateDish(int index) async {
    DishModel updatedDish = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChefEditDishItemScreen(
          dishData: _dishList[index],
        ),
      ),
    );
    if (updatedDish != null) {
      // setState(() {
      //   _dishList[index] = updatedDish;
      // });
      _fetchDishes();
    }
  }

  Widget _buildEmptyDishScreen() {
    return Center(
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 54.0,
              backgroundImage:
                  AssetImage('assets/images/emptyMykitchen@3x.png'),
            ),
            SizedBox(height: 20),
            Text(
              'No Item added yet',
              style: kPrimaryLabelStyle,
            ),
            SizedBox(height: 5),
            SmallButton(
              text: 'ADD ITEM',
              onPressed: () async {
                List<DishModel> addedDishes = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ChefAddMenuItemScreen(),
                  ),
                );
                if (addedDishes != null) {
                  setState(() {
                    _dishList += addedDishes;
                  });
                }
              },
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Kitchen',
          style: kWhiteText,
        ),
        backgroundColor: kPrimaryColor,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Container(
          color: Colors.white,
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TopAppBar(
              //   title: 'All Dishes',
              //   icon: Icons.restaurant_menu,
              //   color: kPrimaryColor,
              // ),
              Container(
                  margin: EdgeInsets.only(bottom: 5.0),
                  padding: EdgeInsets.only(
                      top: 20.0, left: 20.0, bottom: 10.0, right: 10.0),
                  child: Row(
                    children: [
                      Text(
                        'All Added Items',
                        style: kPrimaryLabelStyle,
                      ),
                      Spacer(),
                      InkWell(
                        onTap: () {
                          _fetchDishes();
                          setState(() {});
                        },
                        child: Icon(Icons.refresh),
                      ),
                      SizedBox(width: 20.0),
                      InkWell(
                        onTap: _addDish,
                        child: Icon(Icons.add),
                      ),
                    ],
                  )),
              Expanded(
                child: _dishList.length > 0
                    ? ListView.builder(
                        key: UniqueKey(),
                        itemCount: _dishList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              Container(
                                padding: EdgeInsets.only(
                                    left: 20.0,
                                    top: 5.0,
                                    bottom: 5.0,
                                    right: 20.0),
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
                                  imagePath: _dishList[index].images.length > 0
                                      ? _dishList[index].images[0]
                                      : null,
                                  itemName: _dishList[index].productName,
                                  isVeg: _dishList[index].foodType == 'veg',
                                  isNonVeg:
                                      _dishList[index].foodType == 'non-veg',
                                  supplyArea: _dishList[index].servingArea,
                                  publishStatus: _dishList[index].publishStatus,
                                  onPublishToggle: (value) async {
                                    if (_userData.userStatus == 'Active') {
                                      setState(() {
                                        _loading = true;
                                      });
                                      bool isUpdated = await Dish()
                                          .togglePublish(
                                              dish: _dishList[index]);
                                      if (isUpdated) {
                                        setState(() {
                                          _loading = false;
                                        });
                                        _fetchDishes();
                                      }
                                    } else {
                                      Toast.show(
                                          'Your account is pending for approval',
                                          context,
                                          duration: Toast.LENGTH_LONG);
                                    }
                                  },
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
                    : _buildEmptyDishScreen(),
              ),
              SizedBox(height: 30.0)
            ],
          ),
        ),
      ),
    );
  }
}
