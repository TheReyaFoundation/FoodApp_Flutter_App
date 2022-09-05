import 'package:flutter/material.dart';
import 'package:stringr/stringr.dart';

import '../../../components/large_button.dart';
import '../../../components/veg_non_veg_icon.dart';
import '../../../models/dish_model.dart';
import '../../../services/dish.dart';
import '../chef_edit_dish_item_screen.dart';
import 'components/icon_text_data_card.dart';
import 'components/image_slider.dart';

// ignore: must_be_immutable
class ChefDishDetailScreen extends StatefulWidget {
  const ChefDishDetailScreen({super.key, required this.dishId});

  final String dishId;

  @override
  State<ChefDishDetailScreen> createState() => _ChefDishDetailScreenState();
}

class _ChefDishDetailScreenState extends State<ChefDishDetailScreen> {
  late DishModel _dish;

  bool _isDishUpdated = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      body: WillPopScope(
        onWillPop: () {
          Navigator.pop(context, _isDishUpdated);
          return Future(() => _isDishUpdated);
        },
        child: FutureBuilder(
          future: Dish().getDish(widget.dishId),
          builder: (context, AsyncSnapshot<DishModel?> snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              _dish = snapshot.data!;
              return CustomScrollView(
                slivers: [
                  SliverAppBar(
                    iconTheme: const IconThemeData(
                      color: Colors.white,
                    ),
                    pinned: true,
                    title: const Text(''),
                    expandedHeight: pHeight * 0.35,
                    flexibleSpace: ImageSlider(
                      images: _dish.images,
                    ),
                  ),
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(20.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  SizedBox(
                                    width: 20.0,
                                    height: 20.0,
                                    child: VegNonVegIcon(
                                      isVeg: _dish.foodType == 'veg'
                                          ? true
                                          : false,
                                    ),
                                  ),
                                  const SizedBox(width: 10.0),
                                  Padding(
                                    padding: const EdgeInsets.only(top: 5.0),
                                    child: Text(
                                      _dish.productName.camelCase(),
                                      style: theme.textTheme.headline2,
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(height: 25),
                              Text(
                                _dish.description,
                                textAlign: TextAlign.left,
                                style: theme.textTheme.bodyText1,
                              ),
                              const SizedBox(height: 25),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Order Close Date & Time',
                                bottomText: _dish.orderCloseDateTime ?? '',
                              ),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Dish Supply Start Date & Time',
                                bottomText: _dish.dishSupplyStartDateTime,
                              ),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.access_time,
                                topText: 'Dish Supply Close Date & Time',
                                bottomText: _dish.dishSupplyCloseDateTime,
                              ),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.location_on,
                                topText: 'Supply Location',
                                bottomText: _dish.supplyLocation,
                              ),
                              const SizedBox(height: 15),
                              const Divider(),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.person,
                                topText: 'In 1 Serving',
                                bottomText:
                                    '${_dish.dishWeight} ${_dish.unitType}',
                              ),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.monetization_on,
                                topText: 'Price',
                                bottomText:
                                    '${_dish.currency ?? '...'} ${_dish.price}/ ${_dish.dishPriceType}',
                              ),
                              const SizedBox(height: 15),
                              IconTextDataCard(
                                icon: Icons.group,
                                topText: 'Total Serving Count',
                                bottomText: _dish.servingCount.toString(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        const Divider(),
                        const SizedBox(height: 5.0),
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
                            setState(() {
                              _isDishUpdated = true;
                            });
                          },
                          text: 'EDIT',
                        ),
                        const SizedBox(height: 25.0),
                      ],
                    ),
                  )
                ],
              );
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          },
        ),
      ),
    );
  }
}
