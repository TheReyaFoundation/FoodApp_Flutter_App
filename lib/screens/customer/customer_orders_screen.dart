import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/small_chip.dart';
// import 'package:foodapp_master/models/order_model.dart';
import 'package:foodapp_master/providers/customer_orders_provider.dart';
import 'package:foodapp_master/screens/customer/show_qr_screen.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';
import 'package:foodapp_master/utilities/model_progress_hud.dart';
import 'package:strings/strings.dart';
import 'addReview.dart';
// import 'r';
import 'package:foodapp_master/utilities/size_config.dart';
import 'return.dart';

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
    SizeConfig().init(context);
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final double blockSize = MediaQuery.of(context).size.height / 100;
    double hBlock = MediaQuery.of(context).size.height / 100;
    double wBlock = MediaQuery.of(context).size.width / 100;
    final customerOrdersProvider = Provider.of<CustomerOrdersProvider>(context);
    final orderData = customerOrdersProvider.orders;
    // if(orderData)
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Order History',
        ).tr(),
      ),
      body: Column(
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
            child: SmartRefresher(
              controller: refreshController,
              onRefresh: () {
                customerOrdersProvider.fetchOrders();
                refreshController.refreshCompleted();
              },
              child: orderData != null
                  ? Container(
                child: orderData.length > 0
                    ? ListView.builder(
                  itemCount: orderData.length,
                  itemBuilder: (context, index) {
                    final String productOfferingIds = orderData[index]["providerId"];
                    final order = orderData[index]["productOfferingIds"];
                    var value;
                    order.values.forEach((v){
                      value =v;
                    });
                    return Card(
                      child: Container(
                        margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 2),
                        child: Column(
                          children: [
                            Container(
                              height: hBlock * 14,
                              width: wBlock * 95,
                              child: Row(
                                children: [
                                  Container(
                                    height: hBlock * 13,
                                    width: wBlock * 30,
                                    child: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 8.0,
                                      ),
                                      child: Image.network(
                                        '${value["imageUrl"]}',
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: wBlock * 10),
                                  Expanded(
                                    child: Text(
                                      '${value["dishName"]}',
                                      style: TextStyle(
                                          color: Colors.black,
                                          fontSize: hBlock * 3),
                                    ),
                                  ),
                                ],
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            SizedBox(
                              height: hBlock * 2,
                            ),
                            Container(
                              height: hBlock * 5,
                              width: wBlock * 95,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: Text(
                                      'Track Package',
                                      style: TextStyle(
                                        color: Colors.black,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(5.0),
                                    child: Icon(Icons.arrow_forward_ios),
                                  ),
                                ],
                              ),
                              decoration: BoxDecoration(
                                border: Border(
                                  top: BorderSide(color: Colors.grey),
                                  left: BorderSide(color: Colors.grey),
                                  right: BorderSide(color: Colors.grey),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: (){
                                Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                  builder: (context) => Return()));
                              },
                              child: Container(
                                height: hBlock * 5,
                                width: wBlock * 95,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Text(
                                        'Return or Replace items',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Icon(Icons.arrow_forward_ios),
                                    ),
                                  ],
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: Colors.grey),
                                    left: BorderSide(color: Colors.grey),
                                    right: BorderSide(color: Colors.grey),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: (){
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) => AddReview(order)));
                              },
                              child: Container(
                                height: hBlock * 5,
                                width: wBlock * 95,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Text(
                                        'Write a Product Review',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Icon(Icons.arrow_forward_ios),
                                    ),
                                  ],
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: Colors.grey),
                                    left: BorderSide(color: Colors.grey),
                                    right: BorderSide(color: Colors.grey),
                                  ),
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: (){
                                Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (context) =>
                                            ShowQRScreen(
                                                userOrderId: order[index].userOrderId,
                                                orderId: order[index].orderId,
                                                status: order[index].orderStatus)
                                    )
                                );
                              },
                              child: Container(
                                height: hBlock * 5,
                                width: wBlock * 95,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Text(
                                        'View Order Details',
                                        style: TextStyle(
                                            color: Colors.black,
                                            fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(5.0),
                                      child: Icon(Icons.arrow_forward_ios),
                                    ),
                                  ],
                                ),
                                decoration: BoxDecoration(
                                  border: Border(
                                    top: BorderSide(color: Colors.grey),
                                    left: BorderSide(color: Colors.grey),
                                    right: BorderSide(color: Colors.grey),
                                    bottom: BorderSide(color: Colors.grey),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                    // return Column(
                    //   children: [
                    //     GestureDetector(
                    //       onTap: () {

                    //       },
                    //       child: Padding(
                    //         padding:
                    //             const EdgeInsets.all(12.0),
                    //         child: Container(
                    //           // height: screenSize.height / 3.6,
                    //           width: screenSize.width,
                    //           child: Column(
                    //             mainAxisAlignment: MainAxisAlignment.spaceAround,
                    //             crossAxisAlignment: CrossAxisAlignment.start,
                    //             children: [
                    //               Container(
                    //                 child: Column(
                    //                   mainAxisAlignment: MainAxisAlignment.spaceAround,
                    //                   crossAxisAlignment: CrossAxisAlignment.start,
                    //                   children: [
                    //                     // Text(
                    //                     //   camelize('Product '),
                    //                     //   style: theme
                    //                     //       .textTheme
                    //                     //       .headline1,
                    //                     // ),
                    //                     // Text(
                    //                     //   camelize('Seller Name'),
                    //                     //   style: theme
                    //                     //       .textTheme
                    //                     //       .headline3,
                    //                     // ),
                    //                     RichText(
                    //                       text: TextSpan(
                    //                         text: 'Order ID:\n',
                    //                         style: theme
                    //                             .textTheme
                    //                             .headline3
                    //                             .copyWith(
                    //                                 color:
                    //                                     kLightColor),
                    //                         children: <
                    //                             TextSpan>[
                    //                           TextSpan(
                    //                             // text: '${data[index].userOrderId}',
                    //                             text: "${data[index].message}",
                    //                             style: theme.textTheme.headline2,
                    //                           ),
                    //                         ],
                    //                       ),
                    //                     ),
                    //                     RichText(
                    //                       text: TextSpan(
                    //                         text:
                    //                             'Status\n',
                    //                         style: theme
                    //                             .textTheme
                    //                             .headline3
                    //                             .copyWith(
                    //                                 color:
                    //                                     kLightColor),
                    //                         children: <
                    //                             TextSpan>[
                    //                           // TextSpan(
                    //                           //   text: '${ _orderStatus(data[index].orderStatus)}',
                    //                           //   style: theme.textTheme.headline2.copyWith(color: _getStatusColor(data[index].orderStatus)),
                    //                           // ),
                    //                         ],
                    //                       ),
                    //                     ),
                    //                   ],
                    //                 ),
                    //               ),
                    //               // SizedBox(
                    //               //   height: SizeConfig.blockSizeVertical * 1,
                    //               // ),
                    //               // Row(
                    //               //   mainAxisAlignment:
                    //               //       MainAxisAlignment
                    //               //           .spaceBetween,
                    //               //   children: [
                    //               //     Text(
                    //               //       'Quantity',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //       ),
                    //               //     ),
                    //               //     Text(
                    //               //       '07',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //       ),
                    //               //     ),
                    //               //   ],
                    //               // ),
                    //               // Row(
                    //               //   mainAxisAlignment:
                    //               //       MainAxisAlignment
                    //               //           .spaceBetween,
                    //               //   children: [
                    //               //     Text(
                    //               //       'Status',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //         color:  _getStatusColor(
                    //               //             data[index]
                    //               //                 .orderStatus)
                    //               //       ),
                    //               //     ),
                    //               //     Text(
                    //               //       '${ _orderStatus(
                    //               //           data[index]
                    //               //               .orderStatus)}',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //         color:  _getStatusColor(
                    //               //             data[index]
                    //               //                 .orderStatus)
                    //               //       ),
                    //               //     ),
                    //               //   ],
                    //               // ),
                    //               // Row(
                    //               //   mainAxisAlignment:
                    //               //       MainAxisAlignment
                    //               //           .spaceBetween,
                    //               //   children: [
                    //               //     Text(
                    //               //       'Amount Paid',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //       ),
                    //               //     ),
                    //               //     Text(
                    //               //       '200',
                    //               //       style: TextStyle(
                    //               //         fontSize:
                    //               //             blockSize * 1.8,
                    //               //       ),
                    //               //     ),
                    //               //   ],
                    //               // ),
                    //               SizedBox(
                    //                 height: SizeConfig.blockSizeVertical * 3,
                    //               ),
                    //               // Row(
                    //               //   mainAxisAlignment:
                    //               //       MainAxisAlignment
                    //               //           .spaceAround,
                    //               //   children: [
                    //               //     FlatButton(
                    //               //       color: Colors.purple,
                    //               //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal *12,vertical: SizeConfig.blockSizeVertical * 1.5),
                    //               //       onPressed: () {

                    //               //       },
                    //               //       child: Center(
                    //               //         child: Text(
                    //               //           'Add Review',
                    //               //           style:
                    //               //               TextStyle(
                    //               //             fontSize:
                    //               //                 blockSize *
                    //               //                     1.8,
                    //               //             color: Colors
                    //               //                 .white,
                    //               //           ),
                    //               //         ),
                    //               //       ),
                    //               //     ),
                    //               //     OutlineButton(
                    //               //       padding: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal *12,vertical: SizeConfig.blockSizeVertical * 1.5),
                    //               //       onPressed: () {
                    //               //         Navigator.push(
                    //               //             context,
                    //               //             MaterialPageRoute(
                    //               //                 builder: (context) => Return()));
                    //               //       },
                    //               //       child: Center(
                    //               //         child: Text(
                    //               //           'Return Product',
                    //               //           style:
                    //               //               TextStyle(
                    //               //             fontSize:
                    //               //                 blockSize *
                    //               //                     1.8,
                    //               //             color: Colors
                    //               //                 .purple,
                    //               //           ),
                    //               //         ),
                    //               //       ),
                    //               //       disabledBorderColor: Colors.purple,
                    //               //       highlightedBorderColor: Colors.purple,
                    //               //     ),
                    //               //   ],
                    //               // ),
                    //             ],
                    //           ),
                    //         ),
                    //       ),
                    //     ),
                    //     Divider(),
                    //   ],
                    // );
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
            ),
            // child: Consumer<CustomerOrdersProvider>(
            //   builder: (context, orderData, watch) {
            //     List<Map<String,dynamic>> data = orderData.orders;
            //
            //     // if (data != null && data.length > 0) {
            //     //   data.sort((a, b) {
            //     //     try {
            //     //       return DateTime.parse(b.createdOn)
            //     //           .compareTo(DateTime.parse(a.createdOn));
            //     //     } catch (e) {
            //     //       return b.createdAt.compareTo(a.createdAt);
            //     //     }
            //     //   });
            //     // }
            //     return ;
            //   },
            // ),
          ),
        ],
      ),
    );
  }
}
