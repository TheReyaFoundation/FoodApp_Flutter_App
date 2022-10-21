import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../../components/image_slider.dart';
import '../../../models/dish_model.dart';
import '../../../providers/chef_data_provider.dart';
import '../../../services/dish.dart';
import '../../../services/notification_token.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';
import '../order_pickup_screen.dart';
import '../orders_list_screen/chef_orders_list.dart';
import 'chef_global_orders_page.dart';
import 'chef_local_orders_page.dart';
import 'components/toggle_order_page.dart';

class ChefOrdersScreen extends StatefulWidget {
  const ChefOrdersScreen({super.key});

  @override
  State<ChefOrdersScreen> createState() => _ChefOrdersScreenState();
}

class _ChefOrdersScreenState extends State<ChefOrdersScreen> {
  var notificationToken = NotificationToken();
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  bool _disposed = false;
  String? orderId;
  List<Map> orderPickupList = [];
  bool _loading = false;
  DateTime dateTime = DateTime.now();
  List<DishModel> _localDishList = [];
  List<DishModel> _globalDishList = [];
  bool isFCMCalled = false;
  
  @override
  void initState() {
    _fetchDishes();

    super.initState();
  }

  //This will fetch all the dishes
  void _fetchDishes() async {
    String? userId = PreferenceUtils.getString('userId');
    if (!_disposed) {
      setState(() => _loading = true);
    }
    if (userId != null) {
      List<DishModel>? dishes =
          await Dish().dishListForChefOrders(userId: userId);
      if (dishes != null) {
        if (dishes.isNotEmpty) {
          if (!_disposed) {
            List<DishModel> activeLocalDishes = [];
            List<DishModel> activeGlobalDishes = [];
            for (DishModel d in dishes) {
              //local / my client dishes
              if (d.publishStatus == 'Published' && d.servingArea == 'local') {
                activeLocalDishes.add(d);
              }
              //global / All Users dishes
              if (d.publishStatus == 'Published' && d.servingArea == 'global') {
                activeGlobalDishes.add(d);
              }
            }
            setState(() {
              _localDishList = activeLocalDishes;
              _globalDishList = activeGlobalDishes;
              _loading = false;
            });
          }
          _localDishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          _globalDishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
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

  @override
  void dispose() {
    _disposed = true;
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var chefData = context.watch<ChefDataProvider>().chefData;
    // this will store the device token in db if not saved for notification
    if (chefData != null && chefData.isNotEmpty && !isFCMCalled) {
      isFCMCalled = true;
      notificationToken.initialize(chefData);
    }
    return Scaffold(
      appBar: AppBar(
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Orders'.tr()),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            const ImageSlider(),
            const SizedBox(height: 18.0),
            ToggleOrdersPage(
              pageOne: ChefLocalOrdersPage(
                dishList: _localDishList,
                onPullDown: () {
                  _fetchDishes();
                },
              ),
              pageTwo: ChefGlobalOrdersPage(
                dishList: _globalDishList,
                onPullDown: () {
                  _fetchDishes();
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'orders',
            tooltip: 'See list of orders',
            child: const FaIcon(FontAwesomeIcons.listAlt),
            onPressed: () async {
              Navigator.pushNamed(context, ChefOrdersList.id);
            },
          ),
          const SizedBox(height: 10.0),
          FloatingActionButton(
            tooltip: 'Scan QR or Search by Order ID',
            child: const FaIcon(FontAwesomeIcons.qrcode),
            onPressed: () async {
              bool updateOrder = await Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const OrderPickupScreen()));
              if (updateOrder) {
                _fetchDishes();
              }
            },
          ),
        ],
      ),
    );
  }
}
