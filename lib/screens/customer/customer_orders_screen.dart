import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/models/order_model.dart';
import 'package:foodapp_master/providers/customer_orders_provider.dart';
import 'package:foodapp_master/screens/customer/show_qr_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:foodapp_master/utilities/model_progress_hud.dart';
import 'addReview.dart';

class CustomerOrdersScreen extends StatelessWidget {
  final refreshController = RefreshController();
  String _orderStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'picked') {
      return 'Order Picked';
    } else if (status == 'COD') {
      return 'Order Placed: COD';
    } else if (status == 'partialPicked') {
      return 'Partial Picked';
    } else {
      return 'Payment Failed';
    }
  }

  Color _getStatusColor(status) {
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final double blockSize = MediaQuery.of(context).size.height / 100;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Orders',
        ).tr(),
      ),
      body: ChangeNotifierProvider(
        create: (_) => CustomerOrdersProvider(),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 20.0, 10.0, 0),
              child: Row(
                children: [
                  Text(
                    'Orders History',
                    style: theme.textTheme.headline2,
                  ).tr(),
                ],
              ),
            ),
            Expanded(
              child: Consumer<CustomerOrdersProvider>(
                builder: (context, orderData, _) {
                  List<OrderModel> data = orderData.orders;
                  if (data != null && data.length > 0) {
                    data.sort((a, b) {
                      try {
                        return DateTime.parse(b.createdOn)
                            .compareTo(DateTime.parse(a.createdOn));
                      } catch (e) {
                        return b.createdAt.compareTo(a.createdAt);
                      }
                    });
                  }
                  return SmartRefresher(
                    controller: refreshController,
                    onRefresh: () {
                      orderData.fetchOrders();
                      refreshController.refreshCompleted();
                    },
                    child: data != null
                        ? Container(
                            child: data.length > 0
                                ? ListView.builder(
                                    itemCount: data.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        children: [
                                          GestureDetector(
                                            onTap: () {
                                              Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                      builder: (context) =>
                                                          ShowQRScreen(
                                                              userOrderId: data[
                                                                      index]
                                                                  .userOrderId,
                                                              orderId:
                                                                  data[index]
                                                                      .orderId,
                                                              status: data[
                                                                      index]
                                                                  .orderStatus)));
                                            },
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.all(12.0),
                                              child: Container(
                                                height: screenSize.height / 3.6,
                                                width: screenSize.width,
                                                child: Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceAround,
                                                  children: [
                                                    Row(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        Container(
                                                            height: screenSize
                                                                    .height /
                                                                9,
                                                            width: screenSize
                                                                    .width /
                                                                4,
                                                            child: Image.asset(
                                                              'assets/images/no-dish-image-customer.png',
                                                              fit: BoxFit.fill,
                                                            )),
                                                        SizedBox(
                                                          width: 20,
                                                        ),
                                                        Container(
                                                          height: screenSize
                                                                  .height /
                                                              10,
                                                          child: Column(
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .spaceAround,
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Text(
                                                                'Product Name',
                                                                style: theme
                                                                    .textTheme
                                                                    .headline1,
                                                              ),
                                                              Text(
                                                                'Seller Name',
                                                                style: theme
                                                                    .textTheme
                                                                    .headline3,
                                                              ),
                                                              RichText(
                                                                text: TextSpan(
                                                                  text:
                                                                      'Order ID: ',
                                                                  style: theme
                                                                      .textTheme
                                                                      .headline3
                                                                      .copyWith(
                                                                          color:
                                                                              kLightColor),
                                                                  children: <
                                                                      TextSpan>[
                                                                    TextSpan(
                                                                      text:
                                                                          '${data[index].userOrderId}',
                                                                      style: theme
                                                                          .textTheme
                                                                          .headline3,
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(
                                                      height: 6,
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Quantity',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                        Text(
                                                          '07',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Status',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                        Text(
                                                          'Pending',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Text(
                                                          'Amount Paid',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                        Text(
                                                          '200',
                                                          style: TextStyle(
                                                            fontSize:
                                                                blockSize * 1.8,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceAround,
                                                      children: [
                                                        GestureDetector(
                                                          onTap: () {
                                                            Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                builder: (context) => AddReview()));
                                                          },
                                                          child: Container(
                                                            height: screenSize
                                                                    .height *
                                                                0.05,
                                                            width: screenSize
                                                                    .width /
                                                                2.5,
                                                            child: Center(
                                                              child: Text(
                                                                'Add Review',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize:
                                                                      blockSize *
                                                                          1.8,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                              ),
                                                            ),
                                                            decoration:
                                                                BoxDecoration(
                                                                    color: Colors
                                                                        .purple),
                                                          ),
                                                        ),
                                                        GestureDetector(
                                                          onTap: () {
                                                            final snackBar =
                                                                SnackBar(
                                                              content: Text(
                                                                  'This service is not available yet'),
                                                            );
                                                            Scaffold.of(context)
                                                                .showSnackBar(
                                                                    snackBar);
                                                          },
                                                          child: Container(
                                                            height: screenSize
                                                                    .height *
                                                                0.05,
                                                            width: screenSize
                                                                    .width /
                                                                2.5,
                                                            child: Center(
                                                              child: Text(
                                                                'Return Product',
                                                                style:
                                                                    TextStyle(
                                                                  fontSize:
                                                                      blockSize *
                                                                          1.8,
                                                                  color: Colors
                                                                      .purple,
                                                                ),
                                                              ),
                                                            ),
                                                            decoration: BoxDecoration(
                                                                color: Colors
                                                                    .white,
                                                                border: Border.all(
                                                                    color: Colors
                                                                        .purple)),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ),
                                          Divider(),
                                        ],
                                      );
                                    },
                                  )
                                : Center(
                                    child: Padding(
                                      padding: const EdgeInsets.only(top: 50.0),
                                      child: Column(
                                        children: [
                                          Icon(
                                            Icons.add_shopping_cart,
                                            color: Colors.black12,
                                            size: screenSize.width * 0.25,
                                          ),
                                          Text(
                                            'No Items Yet',
                                            style: theme.textTheme.headline3
                                                .copyWith(color: kLightColor),
                                          ).tr()
                                        ],
                                      ),
                                    ),
                                  ),
                          )
                        : Center(child: loadingWidget()),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
