import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../components/small_button.dart';
import '../../../models/dish_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/chef_data_provider.dart';
import '../../../services/dish.dart';
import '../../../utilities/constants.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';
import '../chef_add_menu_item_screen.dart';
import '../chef_edit_dish_item_screen.dart';
import '../dish_detail_screen/chef_dish_detail_screen.dart';
import 'components/menu_item_card.dart';

class ChefMyKitchenScreen extends StatefulWidget {
  const ChefMyKitchenScreen({super.key});

  @override
  State<ChefMyKitchenScreen> createState() => _ChefMyKitchenScreenState();
}

class _ChefMyKitchenScreenState extends State<ChefMyKitchenScreen> {
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  bool _disposed = false;
  List<DishModel> _dishList = [];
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

  @override
  void initState() {
    super.initState();
    _fetchDishes();
  }

  Future<String?> getUserId() async {
    return PreferenceUtils.getString('userId');
  }

  //fetch active dishes
  void _fetchDishes() async {
    String? userId = await getUserId();
    if (!_disposed) {
      setState(() => _loading = true);
    }
    if (userId != null) {
      List<DishModel>? dishes = await Dish().dishList(userId: userId);
      if (dishes != null) {
        if (dishes.isNotEmpty) {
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
            title: Text(item.productName),
            content: const Text(
                'Are you sure you want to remove dish from today\'s menu list'),
            actions: [
              TextButton(
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: kChefPrimaryColor),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
              TextButton(
                child: const Text(
                  'Remove',
                  style: TextStyle(color: kChefPrimaryColor),
                ),
                onPressed: () async {
                  Navigator.of(context).pop();
                  bool? delete = await _deleteDish(item);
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
  Future<bool?> _deleteDish(item) async {
    setState(() => _loading = true);
    bool? delete = await Dish().delete(item);
    setState(() => _loading = false);
    return delete;
  }

  //add new dish
  void _addDish() async {
    List<DishModel> addedDishes = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ChefAddMenuItemScreen(),
      ),
    );
    _fetchDishes();
  }

  //update dish only if no order placed
  void _updateDish(int index) async {
    DishModel updatedDish = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChefEditDishItemScreen(
          dishData: _dishList[index],
        ),
      ),
    );
    _fetchDishes();
  }

  //empty screen to show if no data available
  Widget _buildEmptyDishScreen(ThemeData theme) {
    return Center(
      child: Container(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 54.0,
              backgroundImage:
                  AssetImage('assets/images/emptyMykitchen@3x.png'),
            ),
            const SizedBox(height: 20),
            Text(
              'No Item added yet',
              style: theme.textTheme.headline3,
            ).tr(),
            const SizedBox(height: 5),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var chefData = context.watch<ChefDataProvider>().chefData;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Kitchen',
        ).tr(),
        actions: [
          IconButton(
            onPressed: _addDish,
            icon: const Icon(Icons.add),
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
                margin: const EdgeInsets.only(bottom: 5.0),
                padding: const EdgeInsets.only(
                    top: 20.0, left: 20.0, bottom: 10.0, right: 10.0),
                child: Text(
                  'All Added Items',
                  style: theme.textTheme.headline2,
                ).tr(),
              ),
              Expanded(
                child: _dishList.isNotEmpty
                    ? ListView.builder(
                        key: UniqueKey(),
                        itemCount: _dishList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 20.0, vertical: 5.0),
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
                                  onPublishToggle: (value) async {
                                    if (chefData != null &&
                                        chefData['userStatus'] == 'Active') {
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
                                      Fluttertoast.showToast(
                                          msg:
                                              'Your account is pending for approval',
                                          toastLength: Toast.LENGTH_LONG);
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
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 20.0),
                                child: Divider(),
                              )
                            ],
                          );
                        },
                      )
                    : _buildEmptyDishScreen(theme),
              ),
              const SizedBox(height: 30.0)
            ],
          ),
        ),
      ),
    );
  }
}
