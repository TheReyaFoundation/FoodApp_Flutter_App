import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/services/dashboard.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:foodapp_master/components/small_chip.dart';

const kTitleTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w600,
  color: Colors.blueGrey,
  fontSize: 16.0,
);

const kPhoneTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w600,
  color: kPrimaryColor,
  fontSize: 16.0,
);

class ChefOrdersList extends StatelessWidget {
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
    final Size screenSize = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'Orders List'.tr(),
          style: kWhiteText,
        ),
        backgroundColor: kPrimaryColor,
      ),
      body: FutureBuilder(
        future: Dashboard().getChefOrdersDataByRange(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            print(snapshot.data['providerOrderLists']['Items']);
            List<dynamic> orderData;
            if (snapshot.data != null &&
                snapshot.data['providerOrderLists'] != {}) {
              orderData = snapshot.data['providerOrderLists']['Items'];
              orderData
                  .sort((a, b) => b['createdAt'].compareTo(a['createdAt']));
            }
            return Container(
              padding: EdgeInsets.only(top: 10.0),
              child: ListView.separated(
                separatorBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return Divider();
                  } else {
                    return SizedBox();
                  }
                },
                itemCount: orderData.length,
                itemBuilder: (context, index) {
                  if (orderData[index]['orderStatus'] != 'created') {
                    return ListTile(
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text('Date: ', style: kPrimaryLabelStyle),
                              Text(
                                '${orderData[index]['createdAt']}',
                                style: kTitleTextStyle,
                              ),
                            ],
                          ),
                          SizedBox(height: 3.0),
                          if (orderData[index]['customerName'] != null)
                            Row(
                              children: [
                                Text(
                                  'Name: ',
                                  style: kPrimaryLabelStyle,
                                ),
                                Text(
                                  '${orderData[index]['customerName']}',
                                  style: kTitleTextStyle,
                                ),
                              ],
                            ),
                          SizedBox(height: 3.0),
                          if (orderData[index]['customerPhone'] != null)
                            Row(
                              children: [
                                SizedBox(height: 3.0),
                                Text(
                                  'Phone: ',
                                  style: kPrimaryLabelStyle,
                                ),
                                InkWell(
                                  onTap: () {
                                    _launchPhoneCall(
                                        orderData[index]['customerPhone']);
                                  },
                                  child: Text(
                                    '${orderData[index]['customerPhone']}',
                                    style: kPhoneTextStyle,
                                  ),
                                ),
                              ],
                            ),
                          if (orderData[index]['customerName'] != null)
                            SizedBox(height: 3.0),
                          if (orderData[index]['deliveryAddress'] != null &&
                              orderData[index]['deliveryAddress'] is Map)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Address: ',
                                  style: kPrimaryLabelStyle,
                                ),
                                InkWell(
                                  onTap: () {
                                    _openMap(
                                        orderData[index]['deliveryAddress']);
                                  },
                                  child: Container(
                                    width: screenSize.width * 0.7,
                                    child: Text(
                                      '${orderData[index]['deliveryAddress']['address']}',
                                      style: TextStyle(
                                        fontFamily: 'Calibre',
                                        fontWeight: FontWeight.w600,
                                        color: Colors.blue,
                                        fontSize: 16.0,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          if (orderData[index]['deliveryAddress'] != null &&
                              orderData[index]['deliveryAddress'] is Map)
                            SizedBox(height: 3.0),
                          Row(
                            children: [
                              Text('Status: ', style: kPrimaryLabelStyle),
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
                          SizedBox(height: 3.0),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Items: ', style: kPrimaryLabelStyle),
                              Column(children: [
                                for (var dishId in orderData[index]
                                        ['productOfferingIds']
                                    .keys)
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            '${orderData[index]['productOfferingIds'][dishId]['dishName']} ',
                                            style: TextStyle(
                                                fontFamily: 'Calibre',
                                                fontWeight: FontWeight.w600,
                                                color: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? Colors.grey
                                                    : Colors.cyan,
                                                fontSize: 16.0,
                                                decoration: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? TextDecoration.lineThrough
                                                    : null),
                                          ),
                                        ],
                                      ),
                                      Row(
                                        children: [
                                          Text(
                                            'Count: ${orderData[index]['productOfferingIds'][dishId]['count']} ',
                                            style: TextStyle(
                                                fontFamily: 'Calibre',
                                                color: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? Colors.grey
                                                    : Colors.cyan,
                                                fontSize: 11.0,
                                                decoration: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? TextDecoration.lineThrough
                                                    : null),
                                          ),
                                          Text(
                                            '| ${orderData[index]['productOfferingIds'][dishId]['isHomeDelivery'] == 'true' ? 'Home Delivery' : 'Pickup'}',
                                            style: TextStyle(
                                                fontFamily: 'Calibre',
                                                color: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? Colors.grey
                                                    : Colors.cyan,
                                                fontSize: 11.0,
                                                decoration: orderData[index][
                                                                    'productOfferingIds']
                                                                [dishId]
                                                            ['orderStatus'] ==
                                                        'picked'
                                                    ? TextDecoration.lineThrough
                                                    : null),
                                          )
                                        ],
                                      ),
                                      SizedBox(height: 8.0),
                                    ],
                                  ),
                              ]),
                            ],
                          ),
                        ],
                      ),
                    );
                  } else {
                    return SizedBox();
                  }
                },
              ),
            );
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
