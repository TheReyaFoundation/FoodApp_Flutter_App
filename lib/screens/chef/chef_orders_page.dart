import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/image_slider.dart';
import 'package:foodapp_master/components/local_global_toggle_page.dart';
import 'package:foodapp_master/components/pickup_icon.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/screens/chef/chef_global_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_local_orders_page.dart';
import 'package:foodapp_master/screens/chef/chef_order_screen_for_web.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/notification_token.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'order_pickup_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/screens/chef/chef_orders_list.dart';
import 'package:provider/provider.dart';

class ChefOrdersPage extends StatefulWidget {
  @override
  _ChefOrdersPageState createState() => _ChefOrdersPageState();
}

class _ChefOrdersPageState extends State<ChefOrdersPage> {
  var notificationToken = NotificationToken();
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  bool _disposed = false;
  String orderId;
  List<Map> orderPickupList = [];
  bool _loading = false;
  DateTime dateTime = DateTime.now();
  List<DishModel> _localDishList = [];
  List<DishModel> _globalDishList = [];

  @override
  void initState() {
    _fetchDishes();
    super.initState();
  }

  void _fetchDishes() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String userId = prefs.getString('userId');
    if (!_disposed) {
      setState(() => _loading = true);
    }
    List<DishModel> dishes = await Dish().dishListForChefOrders(userId: userId);
    if (dishes != null) {
      if (dishes.length > 0) {
        if (!_disposed) {
          List<DishModel> activeLocalDishes = [];
          List<DishModel> activeGlobalDishes = [];
          for (DishModel d in dishes) {
            if (d.publishStatus == 'Published' && d.servingArea == 'local') {
              activeLocalDishes.add(d);
            }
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
    if (chefData != null) {
      notificationToken.initialize(context, chefData);
    }
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Orders'.tr(),
          style: kWhiteText,
        ),
        backgroundColor: kPrimaryColor,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            ImageSlider(),
            SizedBox(height: 18.0),
            LocalGlobalTogglePage(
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
            backgroundColor: kPrimaryColor,
            child: FaIcon(FontAwesomeIcons.listAlt),
            onPressed: () async {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => ChefOrdersList()));
            },
          ),
          SizedBox(height: 10.0),
          FloatingActionButton(
            tooltip: 'Scan QR or Search by Order ID',
            backgroundColor: kPrimaryColor,
            child: FaIcon(FontAwesomeIcons.qrcode),
            onPressed: () async {
              bool updateOrder = await Navigator.push(context,
                  MaterialPageRoute(builder: (context) => OrderPickupScreen()));
              if (updateOrder != null && updateOrder) {
                _fetchDishes();
              }
            },
          ),
        ],
      ),
    );
  }
}
