import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/models/ConsumerOrdersModel.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/models/order_model.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/providers/customer_orders_provider.dart';
import 'package:foodapp_master/screens/customer/show_qr_screen.dart';
import 'package:foodapp_master/services/order.dart' as order;
import 'package:foodapp_master/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class CustomerOrdersScreen extends StatelessWidget {
  final refreshController = RefreshController();
  String _orderStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'picked') {
      return 'Order Picked';
    } else if (status == 'created') {
      return 'Processing Payment';
    } else if (status == 'COD') {
      return 'Order Placed: COD';
    } else {
      return 'Payment Failed';
    }
  }

  Color _getStatusColor(status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'created') {
      return Colors.blue;
    } else if (status == 'COD') {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Orders',
          style: kWhiteText,
        ).tr(),
        backgroundColor: kCustomerPrimaryColor,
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
                    style: kPrimaryLabelStyle,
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
                                          ListTile(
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
                                            leading: FaIcon(
                                              FontAwesomeIcons.shoppingBag,
                                              color: kCustomerPrimaryColor,
                                            ),
                                            title: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                SizedBox(height: 5.0),
                                                RichText(
                                                  text: TextSpan(
                                                    text: 'Order ID: ',
                                                    style: DefaultTextStyle.of(
                                                            context)
                                                        .style,
                                                    children: <TextSpan>[
                                                      TextSpan(
                                                        text:
                                                            '${data[index].userOrderId}',
                                                        style: TextStyle(
                                                            fontWeight:
                                                                FontWeight
                                                                    .bold),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                SizedBox(height: 5.0),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '${data[index].createdAt.day}/${data[index].createdAt.month}/${data[index].createdAt.year}',
                                                      style: TextStyle(
                                                          fontSize: 10.0),
                                                    ),
                                                    SizedBox(width: 5.0),
                                                    SmallChip(
                                                        label: _orderStatus(
                                                            data[index]
                                                                .orderStatus),
                                                        color: _getStatusColor(
                                                            data[index]
                                                                .orderStatus))
                                                  ],
                                                ),
                                                SizedBox(height: 5.0),
                                              ],
                                            ),
                                            trailing: Text(
                                                '${data[index].currency ?? '...'} ${data[index].amount}'),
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
                                            Icons.restaurant_menu,
                                            color: Colors.black12,
                                            size: 100.0,
                                          ),
                                          Text(
                                            'No Orders Yet',
                                            style: kSecondaryLabelStyle,
                                          ).tr()
                                        ],
                                      ),
                                    ),
                                  ),
                          )
                        : Center(child: CircularProgressIndicator()),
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
