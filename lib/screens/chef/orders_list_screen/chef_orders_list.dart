import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../components/small_chip.dart';
import '../../../services/dashboard.dart';
import '../../../utilities/constants.dart';
import 'components/item_details.dart';

class ChefOrdersList extends StatelessWidget {
  static String id = 'chef_orders_list';

  const ChefOrdersList({super.key});

  _launchPhoneCall(String phoneNumber) async {
    String url = 'tel:$phoneNumber';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'Could not call $phoneNumber';
    }
  }

  void _openMap(Map addressData) async {
    final availableMaps = await MapLauncher.installedMaps;

    if (addressData['geoCode'] != null) {
      await availableMaps.first.showMarker(
        coords: Coords(
            addressData['geoCode']['lat'], addressData['geoCode']['long']),
        title: addressData['address'],
      );
    }
  }

  String _getStatus(String status) {
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'cod') {
      return 'COD';
    } else if (status == 'picked') {
      return 'PICKED';
    } else if (status == 'partialPicked') {
      return ' Partially Picked';
    } else {
      return 'FAILED';
    }
  }

  Color _getColor(String status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'cod') {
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
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text('Orders List'.tr()),
        backgroundColor: kChefPrimaryColor,
      ),
      body: FutureBuilder(
        future: Dashboard().getChefOrdersDataByRange(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            late List<dynamic> orderData;
            if (snapshot.data != null &&
                (snapshot.data as Map)['providerOrderLists'] != {}) {
              orderData = (snapshot.data as Map)['providerOrderLists']['Items'];
              orderData
                  .sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
            }
            return Container(
              padding: const EdgeInsets.only(top: 10.0),
              child: ListView.separated(
                separatorBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return const Divider();
                  } else {
                    return const SizedBox();
                  }
                },
                itemCount: orderData.length,
                itemBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return ListTile(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Row(
                          //   children: [
                          //     Text('Order ID: ', style: theme.textTheme.bodyText1),
                          //     Text(
                          //       '${orderData[index]['userOrderId']}',
                          //       style: theme.textTheme.bodyText2,
                          //     ),
                          //     IconButton(
                          //       icon: const Icon(Icons.content_copy),
                          //       onPressed: (){
                          //         Clipboard.setData(ClipboardData(text: "${orderData[index]['userOrderId']}")).then((_) {
                          //           Toast.show('order id copied to clipboard!',
                          //               context,
                          //               duration: Toast.LENGTH_LONG);
                          //         });
                          //       },
                          //       iconSize: 20.0,
                          //       color: Colors.grey,
                          //     ),
                          //   ],
                          // ),
                          // SizedBox(height: 3.0),
                          Row(
                            children: [
                              Text('Date: ', style: theme.textTheme.bodyText1),
                              Text(
                                '${orderData[index]['createdAt']}',
                                style: theme.textTheme.bodyText2,
                              ),
                            ],
                          ),
                          const SizedBox(height: 3.0),
                          if (orderData[index]['customerName'] != null)
                            Row(
                              children: [
                                Text(
                                  'Name: ',
                                  style: theme.textTheme.bodyText1,
                                ),
                                Text(
                                  '${orderData[index]['customerName']}',
                                  style: theme.textTheme.bodyText2,
                                ),
                              ],
                            ),
                          const SizedBox(height: 3.0),
                          if (orderData[index]['customerPhone'] != null)
                            Row(
                              children: [
                                const SizedBox(height: 3.0),
                                Text(
                                  'Phone: ',
                                  style: theme.textTheme.bodyText1,
                                ),
                                InkWell(
                                  onTap: () {
                                    _launchPhoneCall(
                                        orderData[index]['customerPhone']);
                                  },
                                  child: Text(
                                    '${orderData[index]['customerPhone']}',
                                    style: theme.textTheme.bodyText2!
                                        .copyWith(color: theme.primaryColor),
                                  ),
                                ),
                              ],
                            ),
                          if (orderData[index]['customerName'] != null)
                            const SizedBox(height: 3.0),
                          if (orderData[index]['deliveryAddress'] != null &&
                              orderData[index]['deliveryAddress'] is Map)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Address: ',
                                  style: theme.textTheme.bodyText1,
                                ),
                                InkWell(
                                  onTap: () {
                                    _openMap(
                                        orderData[index]['deliveryAddress']);
                                  },
                                  child: SizedBox(
                                    width: screenSize.width * 0.7,
                                    child: Text(
                                      '${orderData[index]['deliveryAddress']['address']}',
                                      style: theme.textTheme.bodyText2!
                                          .copyWith(color: Colors.blue),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (orderData[index]['deliveryAddress'] != null &&
                              orderData[index]['deliveryAddress'] is Map)
                            const SizedBox(height: 3.0),
                          Row(
                            children: [
                              Text('Status: ',
                                  style: theme.textTheme.bodyText1),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4.0),
                                child: SmallChip(
                                  label: _getStatus(orderData[index]
                                          ['orderStatus']
                                      .toLowerCase()),
                                  color: _getColor(orderData[index]
                                          ['orderStatus']
                                      .toLowerCase()),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Items: ', style: theme.textTheme.bodyText1),
                              Column(children: [
                                for (var dishId in orderData[index]
                                        ['productOfferingIds'].keys)
                                  ItemDetails(
                                    orderData: orderData[index],
                                    dishId: dishId,
                                  ),
                              ]),
                            ],
                          ),
                        ],
                      ),
                    );
                  } else {
                    return const SizedBox();
                  }
                },
              ),
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
