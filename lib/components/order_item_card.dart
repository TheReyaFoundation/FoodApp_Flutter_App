import 'package:flutter/material.dart';
import 'package:cricview/components/small_chip.dart';
import 'package:cricview/models/country_data_model.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/providers/gst_and_commission_provider.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:provider/provider.dart';
import 'package:strings/strings.dart';

import 'dish_thumbnail_box.dart';

class OrderItemCard extends StatelessWidget {
  const OrderItemCard({
    @required this.dish,
    @required this.count,
    @required this.price,
    @required this.status,
    this.showStatus,
  });

  final DishModel dish;
  final String count;
  final String price;
  final String status;
  final bool showStatus;

  String _calculatePrice(
      String price, GstAndCommissionProvider gstAndCommission) {
    print('29 '+price);print(gstAndCommission.gst.toString());
    try {
      if (gstAndCommission != null && price != null) {
        double priceWithCommission = double.tryParse(price.toString());
        print('33==='+priceWithCommission.toString());
        int gst = int.parse(gstAndCommission.gst.toStringAsFixed(0));
        print('35==='+gst.toString());
        double priceWithGst = ((priceWithCommission * gst) / 100).toDouble() +
            priceWithCommission;
        print(priceWithGst.toStringAsFixed(0));
        return priceWithGst.toStringAsFixed(0);
      }
    } catch (e) {
      print('error');
      return '';
    }
  }

  Color _getColor(String status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'COD') {
      return Colors.orange;
    } else if (status == 'notPicked') {
      return Colors.green;
    } else {
      return Colors.red;
    }
  }

  String _getStatus(String status) {
    print(status);
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'COD') {
      return 'COD';
    } else if (status == 'picked') {
      return 'PICKED';
    } else if (status == 'notPicked') {
      return 'Not Picked';
    } else {
      return 'FAILED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gstAndCommission = Provider.of<GstAndCommissionProvider>(context);
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.0),
      child: gstAndCommission != null && CountryDataModel != null
          ? Row(
              children: [
                DishThumbnailBox(
                    imagePath: dish!=null && dish.images != null && dish.images.length > 0
                        ? dish.images[0]
                        : null,
                    isVeg: dish.foodType == 'veg' ? true : false,
                    isNonVeg: dish.foodType == 'non-veg' ? true : false),
                SizedBox(width: 10.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width/2.5,
                        child: Text(
                          camelize(dish.productName),
                          overflow: TextOverflow.ellipsis,
                          softWrap: true,
                          maxLines: 1,
                          style: theme.textTheme.headline3,
                        ),
                      ),
                    ),
                    Text(
                      'Supply Starts: ${dish.dishSupplyStartDateTime}',
                      style: TextStyle(fontSize: 8.0),
                    ),
                    Text(
                      'Supply Ends: ${dish.dishSupplyCloseDateTime}',
                      style: TextStyle(fontSize: 8.0),
                    ),
                    SizedBox(height: 5.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Qty: $count',
                          style: theme.textTheme.headline3
                              .copyWith(color: kLightColor),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: 4.0, left: 5.0, right: 5.0),
                          child: Icon(Icons.adjust, size: 5.0),
                        ),
                        if(dish.priceWithCommission != null && gstAndCommission != null )Text(
                          '${dish.currency ?? '...'} ${dish.sellingPrice}', //_calculatePrice(dish.priceWithCommission, gstAndCommission
                          style: theme.textTheme.headline3
                              .copyWith(color: kLightColor),
                        ),
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: 4.0, left: 5.0, right: 5.0),
                          child: Icon(Icons.adjust, size: 5.0),
                        ),
                        if (showStatus != null && showStatus)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5.0),
                            child: SmallChip(
                              label: _getStatus(status).toUpperCase(),
                              color: _getColor(status),
                            ),
                          )
                      ],
                    )
                  ],
                ),
                SizedBox(width: 5.0),
              ],
            )
          : Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}
