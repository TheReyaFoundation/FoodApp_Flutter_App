import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/icon_text_data_card.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/veg_non_veg_icon.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/chef/chef_edit_dish_item_screen.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/components/inr_icons.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';

// ignore: must_be_immutable
class ChefDishDetailScreen extends StatefulWidget {
  ChefDishDetailScreen({@required this.dishId});

  final String dishId;

  @override
  _ChefDishDetailScreenState createState() => _ChefDishDetailScreenState();
}

class _ChefDishDetailScreenState extends State<ChefDishDetailScreen> {
  DishModel _dish;

  bool _isDishUpdated = false;

  CountryDataModel countryDataModel;

  @override
  void initState() {
    super.initState();
    countryDataModel = context.read<CountryDataModel>();
  }

  @override
  Widget build(BuildContext context) {
    final pHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: WillPopScope(
        onWillPop: () {
          Navigator.pop(context, _isDishUpdated);
          return new Future(() => _isDishUpdated);
        },
        child: FutureBuilder(
          future: Dish().getDish(widget.dishId),
          builder: (context, AsyncSnapshot<DishModel> snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              _dish = snapshot.data;
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    iconTheme: IconThemeData(
                      color: Colors.white,
                    ),
                    pinned: true,
                    title: Text(''),
                    expandedHeight: pHeight * 0.35,
                    flexibleSpace: ImageSlider(
                      images: _dish.images ?? [],
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 20.0,
                                    height: 20.0,
                                    child: VegNonVegIcon(
                                      isVeg: _dish.foodType == 'veg'
                                          ? true
                                          : false,
                                    ),
                                  ),
                                  SizedBox(width: 10.0),
                                  Text(
                                    camelize(_dish.productName) ?? '',
                                    style: TextStyle(
                                      fontSize: 20.0,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  )
                                ],
                              ),
                              SizedBox(height: 25),
                              Text(
                                _dish.description ?? '',
                                textAlign: TextAlign.left,
                                style: kPrimaryLabelStyle,
                              ),
                              SizedBox(height: 25),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Order Close Date & Time',
                                bottomText: _dish.orderCloseDateTime ?? '',
                              ),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Dish Supply Start Date & Time',
                                bottomText: _dish.dishSupplyStartDateTime ?? '',
                              ),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Dish Supply Close Date & Time',
                                bottomText: _dish.dishSupplyCloseDateTime ?? '',
                              ),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.location_on,
                                topText: 'Supply Location',
                                bottomText: _dish.supplyLocation ?? '',
                              ),
                              SizedBox(height: 15),
                              Divider(),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.person,
                                topText: 'In 1 Serving',
                                bottomText:
                                    '${_dish.dishWeight ?? ''} ${_dish.unitType ?? ''}',
                              ),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Inr.rupee,
                                topText: 'Price',
                                bottomText:
                                    '${countryDataModel?.currency} ${_dish.price ?? ''}/ ${_dish.dishPriceType ?? ''}',
                              ),
                              SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.group,
                                topText: 'Total Serving Count',
                                bottomText: _dish.servingCount.toString() ?? '',
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20.0),
                        Divider(),
                        SizedBox(height: 5.0),
                        LargeButton(
                          onPressed: () {
                            var updatedDish = Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) {
                                return ChefEditDishItemScreen(
                                  dishData: _dish,
                                );
                              }),
                            );
                            if (updatedDish != null) {
                              setState(() {
                                _isDishUpdated = true;
                              });
                            }
                          },
                          text: 'EDIT',
                        ),
                        SizedBox(height: 25.0),
                      ],
                    ),
                  )
                ],
              );
            } else {
              return Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }
}

class ImageSlider extends StatefulWidget {
  ImageSlider({@required this.images});
  final List<String> images;

  @override
  _ImageSliderState createState() => _ImageSliderState();
}

class _ImageSliderState extends State<ImageSlider> {
  PageController _sliderController = PageController();
  int _currentPage = 0;
  List<String> _images = [];

  initState() {
    super.initState();
    _getImageUrl();
  }

  void _getImageUrl() async {
    if (widget.images != null) {
      ProvideImage provideImage = ProvideImage();
      List<String> urls = await provideImage.getImageUrlList(widget.images);
      if (urls != null) {
        setState(() {
          _images = urls;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final pWidth = MediaQuery.of(context).size.width;
    return Stack(
      children: [
        Container(
          height: double.infinity,
          child: _images.length > 0
              ? PageView.builder(
                  onPageChanged: (index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  controller: _sliderController,
                  itemCount: _images.length,
                  itemBuilder: (context, int index) {
                    return Container(
                      child: CachedNetworkImage(
                        imageUrl: _images[index],
                        fit: BoxFit.cover,
                        placeholder: (context, url) =>
                            CircularProgressIndicator(),
                        errorWidget: (context, url, error) => Icon(Icons.error),
                      ),
                    );
                  })
              : Container(
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/no-image.png',
                    fit: BoxFit.cover,
                  ),
                ),
        ),
        Positioned(
          bottom: 5.0,
          left: pWidth / 2 - 19,
          child: _images.length > 1
              ? Row(
                  children: List.generate(_images.length, (index) {
                    return Container(
                      margin: EdgeInsets.all(2.0),
                      width: 10.0,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color: _currentPage == index
                            ? kPrimaryColor
                            : Colors.white,
                        shape: BoxShape.circle,
                      ),
                    );
                  }),
                )
              : Container(),
        ),
      ],
    );
  }
}
