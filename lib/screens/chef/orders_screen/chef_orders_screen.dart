import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cricview/components/image_slider.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/providers/chef_data_provider.dart';
import 'package:cricview/screens/chef/orders_screen/chef_global_orders_page.dart';
import 'package:cricview/screens/chef/orders_screen/chef_local_orders_page.dart';
import 'package:cricview/services/dish.dart';
import 'package:cricview/services/notification_token.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';
import '../order_pickup_screen.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cricview/screens/chef/orders_list_screen/chef_orders_list.dart';
import 'package:provider/provider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class ChefOrdersScreen extends StatefulWidget {
  @override
  _ChefOrdersScreenState createState() => _ChefOrdersScreenState();
}

class _ChefOrdersScreenState extends State<ChefOrdersScreen> {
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
    super.initState();
    _fetchDishes();
    analytics.setCurrentScreen(screenName: "seller_dashboard_screen");
  }

  //This will fetch all the dishes
  void _fetchDishes() async {
    String userId = PreferenceUtils.getString('userId');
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
            activeGlobalDishes.add(d);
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
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  Widget build(BuildContext context) {

    var chefData = context.watch<ChefDataProvider>().chefData;
    // this will store the device token in db if not saved for notification
    if (chefData != null) {
      notificationToken.initialize(context, chefData);
    }
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text('Dashboard'.tr()),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: ChefGlobalOrdersPage(
          dishList: _globalDishList,
          onPullDown: () {
            _fetchDishes();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Scan QR or Search by Order ID',
        child: FaIcon(FontAwesomeIcons.qrcode),
        onPressed: () async {
          bool updateOrder = await Navigator.push(context,
              MaterialPageRoute(builder: (context) => OrderPickupScreen()));
          if (updateOrder != null && updateOrder) {
            _fetchDishes();
          }
        },
      ),
    );
  }
}
