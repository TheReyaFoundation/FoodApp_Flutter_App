import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/models/ConsumerOrdersModel.dart';
import 'package:foodapp_master/screens/customer/show_qr_screen.dart';
import 'package:foodapp_master/screens/select_role_screen.dart';
import 'package:foodapp_master/services/order.dart' as order;
import 'package:foodapp_master/utilities/constants.dart';
import 'package:persistent_bottom_nav_bar/persistent-tab-view.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CustomerOrdersScreen extends StatelessWidget {
  String _orderStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'picked') {
      return 'Order Picked';
    } else {
      return 'Payment Failed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      body: Column(
        children: [
          Container(
            width: screenSize.width,
            color: kCustomerPrimaryColor,
            child: Padding(
              padding: EdgeInsets.only(
                  top: 20.0, right: 20.0, bottom: 15.0, left: 20.0),
              child: SafeArea(
                child: Column(
                  children: [
                    Container(
                      width: 50.0,
                      child: Image.asset('assets/images/logo-white@3x.png'),
                    ),
                    SizedBox(height: 15.0),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4.0),
                          child: Icon(
                            Icons.history,
                            color: Colors.white,
                            size: 18.0,
                          ),
                        ),
                        SizedBox(width: 5.0),
                        Text(
                          'Account',
                          style: TextStyle(
                            fontFamily: 'Calibre',
                            fontWeight: FontWeight.w500,
                            fontSize: 18.0,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 10.0, 10.0, 0),
            child: Row(
              children: [
                Text(
                  'Orders History',
                  style: kPrimaryLabelStyle,
                ),
                Spacer(),
                FlatButton(
                  onPressed: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    prefs.setString('customerId', null);
                    prefs.setString('customerPhone', null);
                    prefs.setString('customerEmail', null);
                    // Navigator.popUntil(context, ModalRoute.withName('/'));
                    pushNewScreen(
                      context,
                      screen: SelectRoleScreen(),
                      withNavBar: false, // OPTIONAL VALUE. True by default.
                      pageTransitionAnimation:
                          PageTransitionAnimation.cupertino,
                    );
                    // Navigator.pushAndRemoveUntil(
                    //     context,
                    //     MaterialPageRoute(
                    //         builder: (context) => SelectRoleScreen()),
                    //     ModalRoute.withName('/'));
                  },
                  child: Text('Logout'),
                )
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder(
              future: order.Order().consumerOrders(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  ConsumerOrders data = snapshot.data;
                  if (data != null) {
                    data.orders
                        .sort((a, b) => b.createdAt.compareTo(a.createdAt));
                  }
                  return data != null && data.orders.length > 0
                      ? ListView.builder(
                          itemCount: data.orders.length,
                          itemBuilder: (context, index) {
                            return Column(
                              children: [
                                ListTile(
                                  onTap: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (context) => ShowQRScreen(
                                                  userOrderId: data
                                                      .orders[index]
                                                      .userOrderId,
                                                  orderId: data
                                                      .orders[index].orderId,
                                                )));
                                  },
                                  leading: Icon(Icons.fastfood),
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SizedBox(height: 5.0),
                                      RichText(
                                        text: TextSpan(
                                          text: 'Order ID: ',
                                          style: DefaultTextStyle.of(context)
                                              .style,
                                          children: <TextSpan>[
                                            TextSpan(
                                              text:
                                                  '${data.orders[index].userOrderId}',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ],
                                        ),
                                      ),
                                      // Text(
                                      //   'ORDER ID: ${data.orders[index].userOrderId}',
                                      //   style: TextStyle(
                                      //       fontFamily: 'Calibre',
                                      //       fontSize: 15,
                                      //       fontWeight: FontWeight.w500),
                                      // ),
                                      SizedBox(height: 5.0),
                                      Row(
                                        children: [
                                          Text(
                                            '${data.orders[index].createdAt.day}/${data.orders[index].createdAt.month}/${data.orders[index].createdAt.year}',
                                            style: TextStyle(fontSize: 10.0),
                                          ),
                                          SizedBox(width: 5.0),
                                          Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 2.0),
                                            height: 10.0,
                                            decoration: BoxDecoration(
                                                color: data.orders[index]
                                                            .orderStatus ==
                                                        'captured'
                                                    ? Colors.green
                                                    : Colors.red,
                                                borderRadius:
                                                    BorderRadius.circular(3.0)),
                                            child: Align(
                                              alignment: Alignment.center,
                                              child: Text(
                                                _orderStatus(data
                                                    .orders[index].orderStatus),
                                                style: TextStyle(
                                                    fontSize: 8.0,
                                                    color: Colors.white),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 5.0),
                                    ],
                                  ),
                                  trailing: Text(
                                      '₹ ${data.orders[index].amount / 100}'),
                                ),
                                Divider(),
                                // IconButton(
                                //   onPressed: () {
                                //     Navigator.push(
                                //         context,
                                //         MaterialPageRoute(
                                //             builder: (context) => ShowQRScreen(
                                //               userOrderId: data
                                //                   .orders[index].userOrderId,
                                //             )));
                                //   },
                                //   icon: data.orders[index].orderStatus != 'picked'
                                //       ? FaIcon(FontAwesomeIcons.qrcode)
                                //       : FaIcon(FontAwesomeIcons.check),
                                // )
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
                                  Icons.restaurant_menu,
                                  color: Colors.black12,
                                  size: 100.0,
                                ),
                                Text(
                                  'No Orders Yet',
                                  style: kSecondaryLabelStyle,
                                )
                              ],
                            ),
                          ),
                        );
                } else {
                  return Center(child: CircularProgressIndicator());
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
