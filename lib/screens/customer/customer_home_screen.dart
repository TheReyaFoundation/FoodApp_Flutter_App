import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/customer_dish_item_card.dart';
import 'package:foodapp_master/components/dish_search_header.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/user_location_data.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:location/location.dart' as gps;
import 'package:provider/provider.dart';

import 'dish_filter_screen.dart';
import 'location_search.dart';

class CustomerHomeScreen extends StatefulWidget {
  @override
  _CustomerHomeScreenState createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  bool _disposed = false;
  bool _loading = false;
  List<DishModel> _dishList = [];
  List<DishModel> _filteredDish = [];
  gps.LocationData _userLatLong;
  String _customerAddress;
  bool _showFilter = false;
  bool _showKMSlider = false;

  int _radius = 5;
  bool _isOnlyVeg = false;

  @override
  void initState() {
    super.initState();
    if (mounted) {
      _saveUserLocationAndGetDishes();
    }
  }

  void _saveUserLocationAndGetDishes() async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    SharedPreferences prefs = await SharedPreferences.getInstance();
    //get user lat long
    gps.LocationData latLong = await _getUserLatLong();
    //set current lat long in provider
    Provider.of<UserLocationData>(context, listen: false)
        .setUserCurrentLatLong(latLong);
    // //get customer address
    String address = await _getCustomerAddress(latLong);
    //set current lat long in provider
    Provider.of<UserLocationData>(context, listen: false)
        .setUserCurrentAddress(address);
    //save address and latlong to a variable
    setState(() {
      _userLatLong = Provider.of<UserLocationData>(context, listen: false)
          .userCurrentLatLong;
      _customerAddress = Provider.of<UserLocationData>(context, listen: false)
          .userCurrentAddress;
    });
    if (!_disposed) {
      setState(() => _loading = false);
    }
    //fetch dishes
    if (_userLatLong != null) {
      _fetchDishes(lat: _userLatLong.latitude, long: _userLatLong.longitude);
    }
  }

  //get user lat long
  Future<gps.LocationData> _getUserLatLong() async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    LocationHelper locationHelper = LocationHelper();
    gps.LocationData latLong = await locationHelper.getUserLatLong();

    if (latLong != null) {
      if (!_disposed) {
        setState(() => _loading = false);
      }
      return latLong;
    } else {
      if (!_disposed) {
        setState(() => _loading = false);
      }
      return null;
    }
  }

  //get the dishes nearby to the user location
  void _fetchDishes({double lat, double long}) async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    //get logged in userId
    String customerId = await getCustomerId();
    Map userLocation = {
      'Lat': lat,
      'Long': long,
    };

    List<DishModel> dishes = await Dish().nearByDishList(
        customerId: customerId, radius: _radius, userLocation: userLocation);

    if (dishes != null) {
      if (dishes.length > 0) {
        List<DishModel> globalDishes = dishes
            .where((DishModel element) => element.servingArea == 'global')
            .toList();
        if (!_disposed) {
          setState(() {
            _dishList = globalDishes;
            _filteredDish = globalDishes;
            _loading = false;
          });
        }

        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        if (!_disposed) {
          setState(() {
            _dishList = [];
            _filteredDish = [];
            _loading = false;
          });
        }
      }
    } else {
      if (!_disposed) {
        setState(() => _loading = false);
      }
    }
  }

  //get the user current address
  Future<String> _getCustomerAddress(latLong) async {
    if (!_disposed) {
      setState(() => _loading = true);
    }
    LocationHelper locationHelper = LocationHelper();
    if (latLong != null) {
      String address =
          await locationHelper.fetchAddressFromGeoCode(locationData: latLong);

      if (address != null) {
        if (!_disposed) {
          setState(() => _loading = false);
        }
        return address;
      } else {
        if (!_disposed) {
          setState(() => _loading = false);
        }
        return null;
      }
    } else {
      if (!_disposed) {
        setState(() => _loading = false);
      }
      return null;
    }
  }

  //get current user id
  Future<String> getCustomerId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('customerId');
  }

  void _searchDish(String value) {
    if (value.isNotEmpty) {
      List<DishModel> newList = _dishList
          .where((DishModel element) =>
              element.productName.toLowerCase().contains(value.toLowerCase()))
          .toList();
      setState(() {
        _filteredDish = newList;
      });
      // List<DishModel> newDishList = [];
      // for (DishModel dish in _dishList) {
      //   if (dish.productName.contains(value)) {
      //     newDishList.add(dish);
      //   }
      // }
      // setState(() {
      //   _dishList = newDishList;
      // });
    } else {
      setState(() {
        _filteredDish = _dishList;
      });
    }
  }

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

  void _filterDish() async {
    Map filterData = await Navigator.push(
        context, CupertinoPageRoute(builder: (context) => DishFilterScreen()));
    if (filterData != null) {
      setState(() {
        _radius = filterData['km'];
        _isOnlyVeg = filterData['isVegOnly'];
      });
      // if (_isOnlyVeg) {
      //   List<DishModel> newList = _dishList
      //       .where((DishModel element) => element.foodType == 'veg')
      //       .toList();
      //   setState(() {
      //     _filteredDish = newList;
      //   });
      // }
    }
  }

  void changeLocation() async {
    var isLocationSelected =
        await showSearch(context: context, delegate: LocationSearch());
    SharedPreferences prefs = await SharedPreferences.getInstance();
    if (isLocationSelected != null) {
      Map selectedLocation = jsonDecode(prefs.getString('searchedLocation'));
      print(selectedLocation);
      setState(() {
        _customerAddress = selectedLocation['Address'];
      });
      _filteredDish = [];
      _fetchDishes(
          lat: double.parse(selectedLocation['Lat']),
          long: double.parse(selectedLocation['Long']));
    }
  }

  _fetchDishesByRadius() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map selectedLocation = jsonDecode(prefs.getString('searchedLocation'));
    if (selectedLocation != null) {
      Map selectedLocation = jsonDecode(prefs.getString('searchedLocation'));
      setState(() {
        _customerAddress = selectedLocation['Address'];
      });
      _fetchDishes(
          lat: double.parse(selectedLocation['Lat']),
          long: double.parse(selectedLocation['Long']));
    } else {
      _saveUserLocationAndGetDishes();
    }
    setState(() {
      _customerAddress = selectedLocation['Address'];
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Home',
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
        actions: [
          GestureDetector(
            onTap: () {
              changeLocation();
            },
            child: Row(
              children: [
                Text(
                  _customerAddress ?? 'loading',
                  style: TextStyle(
                    fontSize: 14.0,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.location_on),
            onPressed: () async {
              changeLocation();
            },
          ),
        ],
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Column(
          children: [
            SizedBox(height: 10.0),
            DishSearchHeader(
              onSearch: (value) {
                _searchDish(value);
              },
            ),
            // DishSearchHeader(
            //   icon: Icons.location_on,
            //   text: _customerAddress,
            //   onSearch: (value) {
            //     _searchDish(value);
            //   },
            //   onTap: () async {
            //     var isLocationSelected = await showSearch(
            //         context: context, delegate: LocationSearch());
            //     SharedPreferences prefs = await SharedPreferences.getInstance();
            //     if (isLocationSelected != null) {
            //       Map selectedLocation =
            //           jsonDecode(prefs.getString('searchedLocation'));
            //       print(selectedLocation);
            //       setState(() {
            //         _customerAddress = selectedLocation['Address'];
            //       });
            //       _filteredDish = [];
            //       _fetchDishes(
            //           lat: double.parse(selectedLocation['Lat']),
            //           long: double.parse(selectedLocation['Long']));
            //     }
            //   },
            // ),

            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                    left: 20.0, top: 10.0, bottom: 20.0, right: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 18.0),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Nearby Delicacies',
                              style: TextStyle(
                                fontFamily: 'Calibre',
                                fontWeight: FontWeight.w500,
                                fontSize: screenSize.width * 0.05,
                              ),
                            ),
                            Spacer(),
                            InkWell(
                              onTap: _toggleFilters,
                              child: Icon(
                                Icons.sort,
                                color: kBlackIconColor,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          'Discover unique tastes near you',
                          style: TextStyle(
                              fontSize: screenSize.width * 0.045,
                              fontFamily: 'Calibre',
                              fontWeight: FontWeight.w500,
                              color: Color.fromRGBO(147, 159, 174, 1)),
                        ),
                        SizedBox(height: 8.0),
                        if (_showFilter)
                          Row(
                            children: [
                              Row(
                                children: [
                                  Text('Veg Only'),
                                  SizedBox(width: 5.0),
                                  Switch(
                                    value: _isOnlyVeg,
                                    onChanged: (value) {
                                      setState(() {
                                        _isOnlyVeg = value;
                                      });
                                      if (_isOnlyVeg == true) {
                                        List<DishModel> newList = _dishList
                                            .where((DishModel element) =>
                                                element.foodType == 'veg')
                                            .toList();
                                        setState(() {
                                          _filteredDish = newList;
                                        });
                                      } else {
                                        List<DishModel> newList = _dishList
                                            .where((DishModel element) => true)
                                            .toList();
                                        setState(() {
                                          _filteredDish = newList;
                                        });
                                      }
                                    },
                                  ),
                                ],
                              ),
                              Text('Distance: '),
                              SizedBox(width: 5.0),
                              InkWell(
                                  onTap: _toggleKMSlider,
                                  child: Row(
                                    children: [
                                      Text('$_radius km'),
                                      Icon(Icons.arrow_drop_down)
                                    ],
                                  )),
                            ],
                          ),
                        if (_showKMSlider)
                          Container(
                            child: Slider(
                              value: _radius.toDouble(),
                              min: 1,
                              max: 20,
                              label: 10.toString(),
                              onChanged: (double value) {
                                setState(() {
                                  _radius = value.round();
                                });
                              },
                              onChangeEnd: (value) {
                                _fetchDishesByRadius();
                              },
                            ),
                          )
                      ],
                    ),
                    Expanded(
                      child: _filteredDish.length > 0
                          ? ListView.builder(
                              key: UniqueKey(),
                              itemCount: _filteredDish.length,
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    CustomerDishItemCard(
                                      dish: _filteredDish[index],
                                      userLocation: _userLatLong,
                                    ),
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(vertical: 5.0),
                                      child: Divider(),
                                    ),
                                  ],
                                );
                              })
                          : SingleChildScrollView(
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 50.0),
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
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
