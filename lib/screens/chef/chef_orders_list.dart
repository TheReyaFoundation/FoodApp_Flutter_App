import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/services/dashboard.dart';

const kTitleTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w600,
  color: Colors.blueGrey,
  fontSize: 16.0,
);

class ChefOrdersList extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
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
            }
            return Container(
              padding: EdgeInsets.only(top: 10.0),
              child: ListView.separated(
                separatorBuilder: (context, index) {
                  return Divider();
                },
                itemCount: orderData.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Name: ',
                              style: kPrimaryLabelStyle,
                            ),
                            Text(
                              'Test Name',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Phone: ',
                              style: kPrimaryLabelStyle,
                            ),
                            Text(
                              '02115155515',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Address: ',
                              style: kPrimaryLabelStyle,
                            ),
                            Text(
                              'Test address, test city, country',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text('Order id: ', style: kPrimaryLabelStyle),
                            Text(
                              '${orderData[index]['userOrderId']}',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text('Date: ', style: kPrimaryLabelStyle),
                            Text(
                              'Date: ${orderData[index]['createdAt']}',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text('Status: ', style: kPrimaryLabelStyle),
                            Text(
                              '${orderData[index]['orderStatus']}',
                              style: kTitleTextStyle,
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Items: ', style: kPrimaryLabelStyle),
                            Text(
                              'Chicken biryani (Home Delivery)\nGulab Jamun(Pickup)',
                              style: TextStyle(
                                fontFamily: 'Calibre',
                                fontWeight: FontWeight.w600,
                                color: Colors.blue,
                                fontSize: 16.0,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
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
