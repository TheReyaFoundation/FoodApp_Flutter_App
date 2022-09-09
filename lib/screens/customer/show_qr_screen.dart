import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../components/order_item_card.dart';
import '../../components/small_chip.dart';
import '../../models/dish_model.dart';
import '../../services/dish.dart';
import '../../services/order.dart';
import '../../utilities/constants.dart';

class ShowQRScreen extends StatelessWidget {
  final String userOrderId;
  final String orderId;
  final String status;

  const ShowQRScreen(
      {Key? key,
      required this.userOrderId,
      required this.orderId,
      required this.status})
      : super(key: key);

  void _openMap(DishModel dish) async {
    final availableMaps = await MapLauncher.installedMaps;

    await availableMaps.first.showMarker(
      coords: Coords(double.parse(dish.pickupLocation.lat),
          double.parse(dish.pickupLocation.long)),
      title: dish.supplyLocation,
    );
  }

  Color _getColor(String status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'COD') {
      return Colors.orange;
    } else if (status == 'partialPicked') {
      return Colors.green.shade300;
    } else {
      return Colors.red;
    }
  }

  String _getStatus(String status) {
    // // // print(status);
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'COD') {
      return 'COD';
    } else if (status == 'picked') {
      return 'PICKED';
    } else if (status == 'partialPicked') {
      return 'Partial Picked';
    } else {
      return 'FAILED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Center(
            child: Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 30.0),
                  Text(
                    'Show this code while\n picking up your order'
                        .toUpperCase(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ).tr(),
                  const SizedBox(height: 20.0),
                  Container(
                    constraints: const BoxConstraints(maxHeight: 300),
                    child: QrImage(
                      data: userOrderId,
                      version: QrVersions.auto,
                      size: screenSize.width * 0.7,
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Text(
                    'Order id: $userOrderId',
                    style: const TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Order status: ',
                        style: TextStyle(
                            fontSize: 15.0,
                            fontFamily: 'Calibre',
                            fontWeight: FontWeight.w500),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: SmallChip(
                          label: _getStatus(status),
                          color: _getColor(status),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 30.0),
                  Container(
                    child: FutureBuilder(
                      future: Order().getOrderDetailForConsumer(orderId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          // // // print(snapshot.data);
                          Map data = (snapshot.data as Map)['products'];
                          List orders = data.values.toList();
                          List orderIds = orders[0].keys.toList();
                          return Column(
                            children: List.generate(orderIds.length, (index) {
                              // // // print(index);
                              return FutureBuilder(
                                future: Dish().getDish(orderIds[index]),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    DishModel dish = snapshot.data as DishModel;
                                    var dishData = orders[0].values.toList();
                                    return SizedBox(
                                      width: screenSize.width * 0.8,
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              OrderItemCard(
                                                dish: dish,
                                                price: dishData[index]['price']
                                                    .toString(),
                                                count: dishData[index]['count']
                                                    .toString(),
                                                status: status,
                                                showStatus: false,
                                              ),
                                              IconButton(
                                                icon: const FaIcon(
                                                  FontAwesomeIcons.directions,
                                                  color: kCustomerPrimaryColor,
                                                ),
                                                onPressed: () {
                                                  _openMap(dish);
                                                },
                                              )
                                            ],
                                          ),
                                          const Divider(),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return const Center(
                                        child: CircularProgressIndicator());
                                  }
                                },
                              );
                            }),
                          );
                        } else {
                          return Center(
                              child: const CircularProgressIndicator());
                        }
                      },
                    ),
                  ),
                  TextButton.icon(
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('BACK'),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 30.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
