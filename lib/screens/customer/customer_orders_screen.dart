import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:foodapp/components/custom_dialog_box.dart';
import 'package:foodapp/screens/login_screen.dart';
import 'package:foodapp/screens/select_role_screen/select_role_functions.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

import '../../components/small_chip.dart';
import '../../models/order_model.dart';
import '../../providers/customer_orders_provider.dart';
import '../../utilities/constants.dart';
import 'show_qr_screen.dart';

class CustomerOrdersScreen extends StatefulWidget {

  CustomerOrdersScreen({super.key});

  @override
  State<CustomerOrdersScreen> createState() => _CustomerOrdersScreenState();
}

class _CustomerOrdersScreenState extends State<CustomerOrdersScreen> {
  final refreshController = RefreshController();

  bool customerLoggedIn  = false;

  @override
  void initState() {
    customerLoggedIn = isCustomerLoggedIn();
    Logger().e("print customerLoggedIn Value $customerLoggedIn");
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if(customerLoggedIn == false){
        showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  String role = 'Customer';
                                  return CustomDialogBox(
                                    descriptions: "Customer Favourite chefs tab requires you to be login to access thhis feature",
                                    text: "Ok",
                                    title: "Login  Required",
                                    function: () => Navigator.push(context,
        MaterialPageRoute(builder: (context) => LoginScreen(role: role))),
                                  );
                                });
      }
    });
    super.initState();
  }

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
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Orders',
        ).tr(),
      ),
      body: (customerLoggedIn) ? ChangeNotifierProvider(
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
                  List<OrderModel>? data = orderData.orders;
                  if (data != null) {
                    if (data.isNotEmpty) {
                      data.sort((a, b) {
                        try {
                          return DateTime.parse(b.createdOn)
                              .compareTo(DateTime.parse(a.createdOn));
                        } catch (e) {
                          return b.createdAt.compareTo(a.createdAt);
                        }
                      });
                    }
                  }
                  return SmartRefresher(
                    controller: refreshController,
                    onRefresh: () {
                      orderData.fetchOrders();
                      refreshController.refreshCompleted();
                    },
                    child: data != null
                        ? Container(
                            child: data.isNotEmpty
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
                                              color: theme.primaryColor,
                                            ),
                                            title: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const SizedBox(height: 5.0),
                                                RichText(
                                                  text: TextSpan(
                                                    text: 'Order ID: ',
                                                    style: theme
                                                        .textTheme.headline3!
                                                        .copyWith(
                                                            color: kLightColor),
                                                    children: <TextSpan>[
                                                      TextSpan(
                                                        text: data[index]
                                                            .userOrderId,
                                                        style: theme.textTheme
                                                            .headline3,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                const SizedBox(height: 5.0),
                                                Row(
                                                  children: [
                                                    Text(
                                                      '${data[index].createdAt.day}/${data[index].createdAt.month}/${data[index].createdAt.year}',
                                                      style: theme
                                                          .textTheme.headline4,
                                                    ),
                                                    const SizedBox(width: 5.0),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                              bottom: 5.0),
                                                      child: SmallChip(
                                                          label: _orderStatus(
                                                              data[index]
                                                                  .orderStatus),
                                                          color: _getStatusColor(
                                                              data[index]
                                                                  .orderStatus)),
                                                    )
                                                  ],
                                                ),
                                                const SizedBox(height: 5.0),
                                              ],
                                            ),
                                            trailing: Text(
                                              '${data[index].currency} ${data[index].amount}',
                                              style: theme.textTheme.headline3,
                                            ),
                                          ),
                                          const Divider(),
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
                                            size: screenSize.width * 0.25,
                                          ),
                                          Text(
                                            'No Orders Yet',
                                            style: theme.textTheme.headline3!
                                                .copyWith(color: kLightColor),
                                          ).tr()
                                        ],
                                      ),
                                    ),
                                  ),
                          )
                        : const Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
          ],
        ),
      ): Container(
        width: MediaQuery.of(context).size.width,
        height: MediaQuery.of(context).size.height,
        color: Colors.white,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10.0),
              child: Image.asset("assets/images/login_required.jpg"),
            ),
            const SizedBox(height: 20,),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.0),
              child: Text("PLease login to continue the favourite chefs tab requires you to login"),
            ),
          ],
        ),
      )
    );
  }
}
