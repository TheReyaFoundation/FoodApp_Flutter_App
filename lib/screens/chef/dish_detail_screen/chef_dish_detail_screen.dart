import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/veg_non_veg_icon.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/screens/chef/chef_edit_dish_item_screen.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/screens/chef/dish_detail_screen/components/image_slider.dart';
import 'package:foodapp_master/screens/chef/dish_detail_screen/components/icon_text_data_card.dart';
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5.0),
                                    child: Text(
                                      camelize(_dish.productName) ?? '',
                                      style: theme.textTheme.headline2,
                                    ),
                                  )
                                ],
                              ),
                              SizedBox(height: 25),
                              Text(
                                _dish.description ?? '',
                                textAlign: TextAlign.left,
                                style: theme.textTheme.bodyText1,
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
                                icon: Icons.monetization_on,
                                topText: 'Price',
                                bottomText:
                                    '${_dish.currency != null ? _dish.currency : '...'} ${_dish.price ?? ''}/ ${_dish.dishPriceType ?? ''}',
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
