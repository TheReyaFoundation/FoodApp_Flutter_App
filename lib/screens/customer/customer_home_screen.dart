import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/customer_dish_item_card.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/components/image_slider.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/providers/global_dish_provider.dart';
import 'package:foodapp_master/services/notification_token.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'location_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:foodapp_master/main.dart';

class CustomerHomeScreen extends StatefulWidget {
  @override
  _CustomerHomeScreenState createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> with WidgetsBindingObserver {
  var notificationToken = NotificationToken();
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  bool _showFilter = true;
  bool _showKMSlider = false;
  bool _isOnlyVeg = false;
  bool isRefresh = false;
  bool _isDeliveryOnly = false;
  // final Permission _permission = Permission.location;
  // bool _checkingPermission = false;
  // bool _locationDenied = false;
  // bool _callLocationFunction = false;

  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addObserver(this);
  //   WidgetsBinding.instance.addTimingsCallback((timings) async {
  //     await Permission.location.status.asStream().listen((event) {
  //       print("event=================$event");
  //     });
  //   });
  //   Permission _permission = Permission.location;
  //   _checkPermission(_permission);
  // }

  // @override
  // void didChangeAppLifecycleState(AppLifecycleState state) {
  //   super.didChangeAppLifecycleState(state);
  //   if (state == AppLifecycleState.resumed) {
  //     // _locationDenied = false;
  //     // _callLocationFunction = true;
  //     // Permission _permission = Permission.location;
  //     // _checkPermission(_permission);
  //     context.read<GlobalDishProvider>().refresh();
  //     _isOnlyVeg = false;
  //     _isDeliveryOnly = false;
  //   }
  // }

  // Future<void> _checkPermission(Permission permission) async {
  //   try{
  //     final status = await permission.status;
  //     print("permission status $status");
  //     if(status == PermissionStatus.granted){
  //       _locationDenied = false;
  //       setState(() {});
  //     }else{
  //       _locationDenied = true;
  //       setState(() {});
  //     }
      // if (status == PermissionStatus.granted) {
      //   print('Permission granted');
      //   setState(() {
      //     _locationDenied = false;
      //     context.read<GlobalDishProvider>().refresh();
      //     _isOnlyVeg = false;
      //     _isDeliveryOnly = false;
      //   });
      // } else if (status == PermissionStatus.denied) {
      //   print('Permission denied. Show a dialog and again ask for the permission');
      //   await Permission.location.request();
      // } else if (status == PermissionStatus.permanentlyDenied) {
      //   print('Take the user to the settings page.');
      //   setState(() {
      //     _locationDenied = true;
      //   });
      // }
  //   }catch(e){
  //     print("exception occurred in location home");
  //   }
  // }

  void _toggleKMSlider() {
    if (_showKMSlider == true) {
      setState(() {
        _showKMSlider = false;
      });
    } else {
      setState(() {
        _showKMSlider = true;
      });
    }
  }

  void changeLocation() async {
    var isLocationSelected =
        await showSearch(context: context, delegate: LocationSearch());
    if (isLocationSelected != null) {
      Map selectedLocation =
          jsonDecode(PreferenceUtils.getString('searchedLocation'));
      context.read<GlobalDishProvider>().fetchDishes(
            lat: double.parse(selectedLocation['Lat']),
            long: double.parse(selectedLocation['Long']),
          );
    }
  }

  void _resetToCurrentLocation() async {
    context.read<GlobalDishProvider>().resetAddress(null);
    PreferenceUtils.setString('searchedLocation', null);
    context.read<GlobalDishProvider>().fetchDishes();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    // WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    var customerData = context.watch<CustomerDataProvider>().customerData;
    if (customerData != null) {
      notificationToken.initialize(context, customerData);
    }
    GlobalDishProvider globalDishProvider = context.watch<GlobalDishProvider>();
    // if(globalDishProvider.dishList.isEmpty && !_callLocationFunction){
    //   Permission _permission = Permission.location;
    //   print("calling check permission");
    //   _checkPermission(_permission);
    // }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Home',
        ).tr(),
        actions: [
          GestureDetector(
            onTap: () {
              changeLocation();
            },
            child: Row(
              children: [
                context.watch<GlobalDishProvider>().address != null
                    ? Text(
                        context.watch<GlobalDishProvider>().address,
                        style: theme.textTheme.headline3.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w400),
                      )
                    : SpinKitThreeBounce(
                        color: Colors.white,
                        size: 20.0,
                      )
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.gps_fixed),
            onPressed: () async {
              _resetToCurrentLocation();
            },
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverFillRemaining(
            hasScrollBody: true,
            child: Column(
              children: [
                SizedBox(height: 10.0),
                SearchHeader(
                  onSearch: (value) {
                    globalDishProvider.searchDish(value);
                  },
                ),
                Expanded(
                  child: SmartRefresher(
                    controller: _refreshController,
                    enablePullDown: true,
                    onRefresh: () {
                      // _locationDenied = false;
                      // Permission _permission = Permission.location;
                      // _checkPermission(_permission);
                      // _callLocationFunction = true;
                      context.read<GlobalDishProvider>().refresh();
                      _isOnlyVeg = false;
                      _isDeliveryOnly = false;
                      setState(() {});
                      _refreshController.refreshCompleted();
                    },
                    child: SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.only(
                            left: 20.0, top: 10.0, bottom: 20.0, right: 20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: 5.0),
                            //banners
                            ImageSlider(),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (_showFilter == true)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Veg Only',
                                            style: theme.textTheme.headline3
                                                .copyWith(
                                                    fontWeight:
                                                        FontWeight.w400),
                                          ).tr(),
                                          SizedBox(width: 5.0),
                                          Switch(
                                            value: _isOnlyVeg,
                                            onChanged: (value) {
                                              setState(() {
                                                _isOnlyVeg = value;
                                                if (value == true) {
                                                  isRefresh = true;
                                                } else {
                                                  isRefresh = false;
                                                }
                                              });
                                              context
                                                  .read<GlobalDishProvider>()
                                                  .filterDishes(
                                                      isDeliveryOnly:
                                                          _isDeliveryOnly,
                                                      isVegOnly: _isOnlyVeg);
                                              setState(() {});
                                            },
                                          ),
                                        ],
                                      ),
                                      Text(
                                        'Distance: ',
                                        style: theme.textTheme.headline3
                                            .copyWith(
                                                fontWeight: FontWeight.w400),
                                      ).tr(),
                                      SizedBox(width: 5.0),
                                      InkWell(
                                        onTap: _toggleKMSlider,
                                        child: Row(
                                          children: [
                                            Text(
                                              '${globalDishProvider.radius} km',
                                              style: theme.textTheme.headline3
                                                  .copyWith(
                                                      fontWeight:
                                                          FontWeight.w400),
                                            ),
                                            Icon(Icons.arrow_drop_down)
                                          ],
                                        ),
                                      ),
                                      //Delivery Filter
                                      SizedBox(width: 8.0),
                                      FaIcon(
                                        FontAwesomeIcons.biking,
                                        color: kCustomerPrimaryColor,
                                        size: screenSize.width * 0.035,
                                      ),
                                      SizedBox(width: 4.0),
                                      Switch(
                                        value: _isDeliveryOnly,
                                        onChanged: (value) {
                                          setState(() {
                                            _isDeliveryOnly = value;
                                            if (value == true) {
                                              isRefresh = true;
                                            } else {
                                              isRefresh = false;
                                            }
                                          });
                                          context
                                              .read<GlobalDishProvider>()
                                              .filterDishes(
                                                  isDeliveryOnly:
                                                      _isDeliveryOnly,
                                                  isVegOnly: _isOnlyVeg);
                                          setState(() {});
                                        },
                                      ),
                                    ],
                                  ),
                                if (_showKMSlider)
                                  Container(
                                    child: Slider(
                                      value:
                                          globalDishProvider.radius.toDouble(),
                                      min: 1.0,
                                      max: 30.0,
                                      onChanged: (double value) {
                                        globalDishProvider
                                            .setRadius(value.round());
                                      },
                                      onChangeEnd: (value) {
                                        globalDishProvider
                                            .fetchDishesByRadius();
                                        print(
                                            'here $_isDeliveryOnly  $_isOnlyVeg');
                                        _isOnlyVeg = false;
                                        _isDeliveryOnly = false;
                                        setState(() {});
                                      },
                                    ),
                                  )
                              ],
                            ),
                            SizedBox(height: 10.0),
                            if (context
                                .watch<GlobalDishProvider>()
                                .isLargeRadius)
                              Container(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Divider(),
                                    Text(
                                      'No Dishes found near you.',
                                      style: theme.textTheme.headline2,
                                    ),
                                    Text(
                                      'Showing results outside your local radius',
                                      style: theme.textTheme.subtitle2,
                                    ),
                                    SizedBox(height: 20.0),
                                  ],
                                ),
                              ),
                            globalDishProvider.filteredDish != null
                                ? Container(
                                    child: globalDishProvider
                                                .filteredDish.length >
                                            0
                                        ? Column(
                                            children: List.generate(
                                                globalDishProvider.filteredDish
                                                    .length, (index) {
                                              return Column(
                                                key: isRefresh
                                                    ? UniqueKey()
                                                    : null,
                                                children: [
                                                  CustomerDishItemCard(
                                                    isRefresh: isRefresh,
                                                    dish: globalDishProvider
                                                        .filteredDish[index],
                                                    userLocation:
                                                        globalDishProvider
                                                            .userLatLong,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            vertical: 5.0),
                                                    child: Divider(),
                                                  ),
                                                ],
                                              );
                                            }),
                                          ) :
                                    Center(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 50.0),
                                              child: Column(
                                                children: [
                                                  Icon(
                                                    Icons.restaurant_menu,
                                                    color: Colors.black12,
                                                    size:
                                                        screenSize.width * 0.2,
                                                  ),
                                                  Text(
                                                    'No Dishes Found Near You',
                                                    style: theme
                                                        .textTheme.headline3
                                                        .copyWith(
                                                            color: kLightColor),
                                                  ).tr(),
                                                ],
                                              ),
                                            ),
                                          ),
                                  )
                                : Center(
                                    child: CircularProgressIndicator(),
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
