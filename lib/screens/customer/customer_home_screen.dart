import 'dart:convert';

// import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

// import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cricview/components/customer_dish_item_card.dart';
import 'package:cricview/components/dish_search_header.dart';

// import 'package:cricview/components/image_slider.dart';
import 'package:cricview/providers/customer_data_provider.dart';
import 'package:cricview/providers/global_dish_provider.dart';
import 'package:cricview/services/notification_token.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:provider/provider.dart';
import 'location_search.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

// import 'package:flutter/services.dart';
import 'package:cricview/models/dish_model.dart';

class CustomerHomeScreen extends StatefulWidget {
  @override
  _CustomerHomeScreenState createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  var notificationToken = NotificationToken();
  RefreshController _refreshController =
      RefreshController(initialRefresh: false);

  // bool _showFilter = true;
  // bool _showKMSlider = false;
  // bool _isOnlyVeg = false;
  bool isRefresh = false;

  // bool _isDeliveryOnly = false;

  // void _toggleKMSlider() {
  //   if (_showKMSlider == true) {
  //     setState(() {
  //       _showKMSlider = false;
  //     });
  //   } else {
  //     setState(() {
  //       _showKMSlider = true;
  //     });
  //   }
  // }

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
    super.dispose();
  }

  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    super.initState();
    analytics.setCurrentScreen(screenName: "buyer_home_screen");

    // context.read<GlobalDishProvider>().refresh();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.read<GlobalDishProvider>().filteredDish != null)
        context.read<GlobalDishProvider>().searchDish('');
    });
  }

  @override
  Widget build(BuildContext context) {
    // print("build refreshed");
    SizeConfig().init(context);
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    var customerData = context.watch<CustomerDataProvider>().customerData;
    if (customerData != null) {
      notificationToken.initialize(context, customerData);
    }
    GlobalDishProvider globalDishProvider = context.watch<GlobalDishProvider>();
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Store',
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
                    // print('value $value');
                    // imageCache.clear();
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
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.only(
                                left: 20.0,
                                top: 10.0,
                                bottom: 20.0,
                                right: 20.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(height: 5.0),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // if (_showFilter == true)
                                    //   Row(
                                    //     children: [
                                    //       Text(
                                    //         'Distance: ',
                                    //         style: theme.textTheme.headline3
                                    //             .copyWith(
                                    //                 fontWeight: FontWeight.w400),
                                    //       ).tr(),
                                    //       SizedBox(width: 5.0),
                                    //       InkWell(
                                    //         onTap: _toggleKMSlider,
                                    //         child: Row(
                                    //           children: [
                                    //             Text(
                                    //               '${globalDishProvider.radius} km',
                                    //               style: theme.textTheme.headline3
                                    //                   .copyWith(
                                    //                       fontWeight:
                                    //                           FontWeight.w400),
                                    //             ),
                                    //             Icon(Icons.arrow_drop_down)
                                    //           ],
                                    //         ),
                                    //       ),
                                    //       //Delivery Filter
                                    //       SizedBox(width: 8.0),
                                    //       // FaIcon(
                                    //       //   FontAwesomeIcons.biking,
                                    //       //   color: kCustomerPrimaryColor,
                                    //       //   size: screenSize.width * 0.035,
                                    //       // ),
                                    //       // SizedBox(width: 5.0),
                                    //       // Switch(
                                    //       //   value: _isDeliveryOnly,
                                    //       //   onChanged: (value) {
                                    //       //     setState(() {
                                    //       //       _isDeliveryOnly = value;
                                    //       //       if (value == true) {
                                    //       //         isRefresh = true;
                                    //       //       } else {
                                    //       //         isRefresh = false;
                                    //       //       }
                                    //       //     });
                                    //       //     context
                                    //       //         .read<GlobalDishProvider>()
                                    //       //         .filterDishes(
                                    //       //             isDeliveryOnly:
                                    //       //                 _isDeliveryOnly,
                                    //       //             isVegOnly: _isOnlyVeg);
                                    //       //     setState(() {});
                                    //       //   },
                                    //       // ),
                                    //     ],
                                    //   ),
                                    // if (_showKMSlider)
                                    //   Container(
                                    //     child: Slider(
                                    //       value:
                                    //           globalDishProvider.radius.toDouble(),
                                    //       min: 1.0,
                                    //       max: 30.0,
                                    //       onChanged: (double value) {
                                    //         globalDishProvider
                                    //             .setRadius(value.round());
                                    //       },
                                    //       onChangeEnd: (value) {
                                    //         globalDishProvider
                                    //             .fetchDishesByRadius();
                                    //       },
                                    //     ),
                                    //   )
                                  ],
                                ),
                                SizedBox(height: 10.0),
                                if (context
                                    .watch<GlobalDishProvider>()
                                    .isLargeRadius)
                                  Container(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Divider(),
                                        Text(
                                          'No Items found near you.',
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
                                                    globalDishProvider
                                                        .filteredDish
                                                        .length, (index) {
                                                  DishModel dish =
                                                      globalDishProvider
                                                          .filteredDish[index];
                                                  return Column(
                                                    key: isRefresh
                                                        ? UniqueKey()
                                                        : null,
                                                    children: [
                                                      CustomerDishItemCard(
                                                        Key(dish.productName),
                                                        isRefresh: isRefresh,
                                                        dish: dish,
                                                        userLocation:
                                                            globalDishProvider
                                                                .userLatLong,
                                                      ),
                                                      Padding(
                                                        padding: EdgeInsets
                                                            .symmetric(
                                                                vertical: 2.0),
                                                        // child: Divider(),
                                                      ),
                                                    ],
                                                  );
                                                }),
                                              )
                                            : Center(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          top: 50.0),
                                                  child: Column(
                                                    children: [
                                                      Icon(
                                                        Icons.add_shopping_cart,
                                                        color: Colors.black12,
                                                        size: screenSize.width *
                                                            0.2,
                                                      ),
                                                      Text(
                                                        'No Items Found Near You',
                                                        style: theme
                                                            .textTheme.headline3
                                                            .copyWith(
                                                                color:
                                                                    kLightColor),
                                                      ).tr(),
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
                                                    18,
                                          ),
                                          loadingWidget(),
                                          // Spacer(),
                                        ],
                                      ),
                              ],
                            ),
                          ),
                        ],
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
