import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/customer_dish_item_card.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/components/image_slider.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/providers/global_dish_provider.dart';
import 'package:foodapp_master/services/notification_token.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import 'location_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CustomerHomeScreen extends StatefulWidget {
  @override
  _CustomerHomeScreenState createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  var notificationToken = NotificationToken();
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  bool _showFilter = true;
  bool _showKMSlider = false;
  bool _isOnlyVeg = false;
  bool isRefresh = false;
  bool _isDeliveryOnly = false;

  void _toggleFilters() {
    if (_showFilter == true) {
      setState(() {
        _showFilter = false;
        _showKMSlider = false;
      });
    } else {
      setState(() {
        _showFilter = true;
      });
    }
  }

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
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (isLocationSelected != null) {
      Map selectedLocation = jsonDecode(prefs.getString('searchedLocation'));
      context.read<GlobalDishProvider>().fetchDishes(
            lat: double.parse(selectedLocation['Lat']),
            long: double.parse(selectedLocation['Long']),
          );
    }
  }

  bool _isClosed(DishModel dish) {
    DateTime timeNow = DateTime.now();
    var format = DateFormat("h:mma, dd MMMM yyyy");
    DateTime endTime = format.parse(dish.orderCloseDateTime);
    if (timeNow.isBefore(endTime)) {
      return false;
    } else {
      return true;
    }
  }

  void _resetToCurrentLocation() async {
    context.read<GlobalDishProvider>().resetAddress(null);
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('searchedLocation', null);
    context.read<GlobalDishProvider>().fetchDishes();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    var customerData = context.watch<CustomerDataProvider>().customerData;
    if (customerData != null) {
      notificationToken.initialize(context, customerData);
    }
    GlobalDishProvider globalDishProvider = context.watch<GlobalDishProvider>();
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Home',
          style: kWhiteText,
        ).tr(),
        backgroundColor: kCustomerPrimaryColor,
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
                        style: TextStyle(
                          fontSize: 14.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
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
                DishSearchHeader(
                  onSearch: (value) {
                    globalDishProvider.searchDish(value);
                  },
                ),
                Expanded(
                  child: SmartRefresher(
                    controller: _refreshController,
                    enablePullDown: true,
                    onRefresh: () {
                      context.read<GlobalDishProvider>().refresh();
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
                            ImageSlider(),
                            // SizedBox(height: 18.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Row(
                                //   children: [
                                //     Text(
                                //       'Nearby Delicacies',
                                //       style: TextStyle(
                                //         fontFamily: 'Calibre',
                                //         fontWeight: FontWeight.w500,
                                //         fontSize: screenSize.width * 0.05,
                                //       ),
                                //     ).tr(),
                                //     Spacer(),
                                //     InkWell(
                                //       onTap: _toggleFilters,
                                //       child: Icon(
                                //         Icons.sort,
                                //         color: kBlackIconColor,
                                //       ),
                                //     ),
                                //   ],
                                // ),
                                // Text(
                                //   'Discover unique tastes near you',
                                //   style: TextStyle(
                                //       fontSize: screenSize.width * 0.045,
                                //       fontFamily: 'Calibre',
                                //       fontWeight: FontWeight.w500,
                                //       color: Color.fromRGBO(147, 159, 174, 1)),
                                // ).tr(),
                                // SizedBox(height: 8.0),
                                if (_showFilter == true)
                                  Row(
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            'Veg Only',
                                            style: TextStyle(
                                                fontSize:
                                                    screenSize.width * 0.03),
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
                                        style: TextStyle(
                                            fontSize: screenSize.width * 0.03),
                                      ).tr(),
                                      SizedBox(width: 5.0),
                                      InkWell(
                                        onTap: _toggleKMSlider,
                                        child: Row(
                                          children: [
                                            Text(
                                              '${globalDishProvider.radius} km',
                                              style: TextStyle(
                                                  fontSize:
                                                      screenSize.width * 0.03),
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
                                      SizedBox(width: 5.0),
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
                                      style: kPrimaryLabelStyle,
                                    ),
                                    Text(
                                      'Showing results outside your local radius',
                                      style: kSecondaryLabelStyle,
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
                                          )
                                        : Center(
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  top: 50.0),
                                              child: Column(
                                                children: [
                                                  Icon(
                                                    Icons.restaurant_menu,
                                                    color: Colors.black12,
                                                    size: 100.0,
                                                  ),
                                                  Text(
                                                    'No Dishes Found Near You',
                                                    style: kSecondaryLabelStyle,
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
