import 'package:flutter/material.dart';
import 'package:foodapp_master/components/order_item_card.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/order.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:easy_localization/easy_localization.dart';

class ShowQRScreen extends StatelessWidget {
  final String userOrderId;
  final String orderId;

  const ShowQRScreen(
      {Key key, @required this.userOrderId, @required this.orderId})
      : super(key: key);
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
                  SizedBox(height: 30.0),
                  Text(
                    'Show this code while\n picking up your order'
                        .toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ).tr(),
                  SizedBox(height: 20.0),
                  QrImage(
                    data: userOrderId,
                    version: QrVersions.auto,
                    size: screenSize.width * 0.7,
                  ),
                  SizedBox(height: 10.0),
                  Text(
                    'Order id: $userOrderId',
                    style: TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 30.0),
                  Container(
                    child: FutureBuilder(
                      future: Order().getOrderDetailForConsumer(orderId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          Map data = snapshot.data['products'];
                          List orders = data.values.toList();
                          List orderIds = orders[0].keys.toList();
                          print(orders[0].values.toList());
                          return Column(
                            children: List.generate(orderIds.length, (index) {
                              print(index);
                              return FutureBuilder(
                                future: Dish().getDish(orderIds[index]),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    DishModel dish = snapshot.data;
                                    var dishData = orders[0].values.toList();
                                    return Container(
                                      width: screenSize.width * 0.7,
                                      child: Column(
                                        children: [
                                          OrderItemCard(
                                            dish: dish,
                                            price: dishData[index]['price']
                                                .toString(),
                                            count: dishData[index]['count']
                                                .toString(),
                                          ),
                                          Divider(),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return Center(
                                        child: CircularProgressIndicator());
                                  }
                                },
                              );
                            }),
                          );
                        } else {
                          return CircularProgressIndicator();
                        }
                      },
                    ),
                  ),
                  FlatButton.icon(
                    icon: Icon(Icons.arrow_back),
                    label: Text('BACK'),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(height: 30.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
