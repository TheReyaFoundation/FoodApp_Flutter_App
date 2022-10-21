import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:location/location.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:stringr/stringr.dart';

import '../../components/customer_dish_item_card.dart';
import '../../models/dish_model.dart';
import '../../services/dish.dart';
import '../../services/locationHelper.dart';
import '../../services/provide_image.dart';
import '../../services/user_data.dart';

class KitchenScreen extends StatefulWidget {
  const KitchenScreen(
      {super.key, required this.chefId, required this.chefPhone});

  final String chefId;
  final String chefPhone;
  @override
  State<KitchenScreen> createState() => _KitchenScreenState();
}

class _KitchenScreenState extends State<KitchenScreen> {
  bool _veg = false;
  bool _loading = false;
  Map<String, dynamic> _chefData = {};
  List<DishModel> _dishList = [];
  List<DishModel> _filteredDishList = [];
  String _profileImageUrl = '';
  LocationData? userLatLong;
  bool isRefresh = false;
  late OverlayEntry _popupDialog;

  @override
  void initState() {
    _getChefData();
    _fetchDishes();
    super.initState();
  }

  OverlayEntry _createPopupDialog(String url, String username) {
    return OverlayEntry(
      builder: (context) => AnimatedDialog(
        child: _createPopupContent(url, username),
      ),
    );
  }

  Widget _createPopupContent(String url, String username) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _createPhotoTitle(username),
              CachedNetworkImage(
                imageUrl: url,
                fit: BoxFit.fitWidth,
              ),
              // _createActionBar(),
            ],
          ),
        ),
      );

  Widget _createPhotoTitle(String username) => Container(
        padding: const EdgeInsets.fromLTRB(10.0, 5.0, 10.0, 5.0),
        width: double.infinity,
        color: Colors.grey,
        child: Text(username, style: const TextStyle(color: Colors.white)),
      );

  Widget _createActionBar() => Container(
        padding: const EdgeInsets.symmetric(vertical: 5.0),
        color: Theme.of(context).primaryColor,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const [
            Icon(
              Icons.favorite_border,
              color: Colors.white,
            ),
            Icon(
              Icons.chat_bubble_outline,
              color: Colors.white,
            ),
            Icon(
              Icons.send,
              color: Colors.white,
            ),
          ],
        ),
      );

  void _getChefData() async {
    setState(() => _loading = true);
    Map chefDetails =
        await UserData().getCustomerData(phoneNumber: widget.chefPhone);
    setState(() {
      _chefData = chefDetails['User'];
      _loading = false;
    });
    _getImageUrl();
  }

  void _fetchDishes() async {
    String userId = widget.chefId;
    setState(() => _loading = true);
    List<DishModel>? dishes = await Dish().dishList(userId: userId);
    // // // print(dishes.length);
    if (dishes != null) {
      if (dishes.isNotEmpty) {
        setState(() {
          _dishList = dishes;
          _filteredDishList = dishes;
          _loading = false;
        });
        _dishList.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      } else {
        if (mounted) setState(() => _loading = false);
      }
    } else {
      if (mounted) setState(() => _loading = false);
    }
    //get user lat long
    LocationData? latLong = await _getUserLatLong();
    setState(() {
      if (latLong != null) {
        userLatLong = latLong;
      }
    });
  }

  void _getImageUrl() async {
    if (_chefData['profileImage'] != null) {
      ProvideImage provideImage = ProvideImage();
      String? url = await provideImage.getImageUrl(_chefData['profileImage']);
      setState(() {
        if (url != null) {
          _profileImageUrl = url;
        }
      });
    }
  }

  //get user lat long
  Future<LocationData?> _getUserLatLong() async {
    setState(() => _loading = true);
    LocationHelper locationHelper = LocationHelper();
    LocationData? latLong = await locationHelper.getUserLatLong();

    if (latLong != null) {
      if (mounted) {
        setState(() => _loading = false);
      }
      return latLong;
    } else {
      if (mounted) {
        setState(() => _loading = false);
      }
      return null;
    }
  }

  // bool _isClosed(DishModel dish) {
  //   DateTime timeNow = DateTime.now();
  //   var format = DateFormat("h:mma, dd MMMM yyyy");
  //   DateTime endTime = format.parse(dish.orderCloseDateTime);
  //   if (timeNow.isBefore(endTime)) {
  //     return false;
  //   } else {
  //     return true;
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    final pWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              iconTheme: const IconThemeData(
                color: Colors.white,
              ),
              pinned: true,
              title: const Text(''),
              expandedHeight: pHeight * 0.35,
              flexibleSpace: FlexibleSpaceBar(
                background: _profileImageUrl != null
                    ? GestureDetector(
                        // onLongPress: () {
                        //   _popupDialog = _createPopupDialog(_profileImageUrl,
                        //       camelize(_chefData['fullName']));
                        //   Overlay.of(context).insert(_popupDialog);
                        // },
                        // remove the OverlayEntry from Overlay, so it would be hidden
                        onLongPressEnd: (details) => _popupDialog.remove(),
                        child: CachedNetworkImage(
                          imageUrl: _profileImageUrl,
                          fit: BoxFit.cover,
                          useOldImageOnUrlChange: false,
                          placeholder: (context, url) =>
                              const Center(child: CircularProgressIndicator()),
                          errorWidget: (context, url, error) =>
                              const Icon(Icons.error),
                        ),
                      )
                    : Image.asset(
                        'assets/images/no-image.png',
                        fit: BoxFit.cover,
                      ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    child: Row(
                      children: [
                        _chefData != null
                            ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _chefData['fullName']
                                        .toString()
                                        .camelCase(),
                                    style: theme.textTheme.bodyText1,
                                  ),
                                  Text(
                                    _chefData['address'] ?? '',
                                    style: theme.textTheme.headline4,
                                  ),
                                  // DishRatingIconText(),
                                ],
                              )
                            : const SpinKitThreeBounce(
                                color: Colors.blue,
                                size: 30.0,
                              ),
                        const Spacer(),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Text('Veg Only').tr(),
                                Switch(
                                    activeColor: Theme.of(context)
                                        .appBarTheme
                                        .backgroundColor,
                                    value: _veg,
                                    onChanged: (value) {
                                      setState(() {
                                        if (value == true) {
                                          isRefresh = true;
                                        } else {
                                          isRefresh = false;
                                        }
                                      });
                                      List<DishModel> dishList = [];
                                      if (value == true) {
                                        dishList = _filteredDishList
                                            .where((element) =>
                                                element.foodType == 'veg')
                                            .toList();
                                        if (mounted) {
                                          setState(() {
                                            _veg = value;
                                            _filteredDishList = dishList;
                                          });
                                        }
                                      } else {
                                        if (mounted) {
                                          setState(() {
                                            _veg = value;
                                            _filteredDishList = _dishList;
                                          });
                                        }
                                      }
                                    }),
                              ],
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.0),
                    child: Divider(),
                  ),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Container(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 20.0),
                            _filteredDishList.isNotEmpty
                                ? Column(
                                    children: _filteredDishList.isNotEmpty
                                        ? List.generate(
                                            _filteredDishList.length, (index) {
                                            if (_filteredDishList[index]
                                                    .servingArea ==
                                                'local') {
                                              // // // print("dish publish status${_filteredDishList[index].publishStatus}\n");
                                              return Column(
                                                key: isRefresh
                                                    ? UniqueKey()
                                                    : null,
                                                children: [
                                                  if (_filteredDishList[index]
                                                          .publishStatus ==
                                                      "Published") ...[
                                                    CustomerDishItemCard(
                                                      userLocation: userLatLong,
                                                      dish: _filteredDishList[
                                                          index],
                                                    ),
                                                    const CustomDivider(),
                                                  ],
                                                ],
                                              );
                                            } else {
                                              return const SizedBox();
                                            }
                                          })
                                        : [],
                                  )
                                : Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                          top: 10.0, bottom: 20.0),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.restaurant_menu,
                                            color: Colors.black12,
                                            size: pWidth * 0.25,
                                          ),
                                          Text(
                                            'No Active Dishes Found',
                                            style: theme.textTheme.headline4,
                                          ).tr()
                                        ],
                                      ),
                                    ),
                                  ),
                            const SizedBox(height: 20.0),
                            Text(
                              'Our Measure for your Safety',
                              style: theme.textTheme.bodyText1,
                            ).tr(),
                            const SizedBox(height: 10.0),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.blueGrey,
                                        borderRadius:
                                            BorderRadius.circular(10.0)),
                                    height: 100.0,
                                    width: 200.0,
                                    child: Image.asset(
                                      'assets/images/safety1.png',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                  const SizedBox(width: 20.0),
                                  Container(
                                    decoration: BoxDecoration(
                                        color: Colors.blueGrey,
                                        borderRadius:
                                            BorderRadius.circular(10.0)),
                                    height: 100.0,
                                    width: 200.0,
                                    child: Image.asset(
                                      'assets/images/safety2.png',
                                      fit: BoxFit.fill,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 40.0),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CustomDivider extends StatelessWidget {
  const CustomDivider({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: Divider(),
    );
  }
}

// This a widget to implement the image scale animation, and background grey out effect.
class AnimatedDialog extends StatefulWidget {
  const AnimatedDialog({Key? key, required this.child}) : super(key: key);

  final Widget child;

  @override
  State<StatefulWidget> createState() => AnimatedDialogState();
}

class AnimatedDialogState extends State<AnimatedDialog>
    with TickerProviderStateMixin {
  late AnimationController controller;
  late Animation<double> opacityAnimation;
  late Animation<double> scaleAnimation;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
        value: 0.5, duration: const Duration(milliseconds: 400), vsync: this);
    scaleAnimation =
        CurvedAnimation(parent: controller, curve: Curves.easeOutExpo);
    opacityAnimation = Tween<double>(begin: 0.0, end: 0.6).animate(
        CurvedAnimation(parent: controller, curve: Curves.easeOutExpo));

    controller.addListener(() => setState(() {}));
    controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withOpacity(opacityAnimation.value),
      child: Center(
        child: FadeTransition(
          opacity: scaleAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: widget.child,
          ),
        ),
      ),
    );
  }
}
