import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stringr/stringr.dart';

import '../models/country_data_model.dart';
import '../models/dish_model.dart';
import '../providers/gst_and_commission_provider.dart';
import '../utilities/constants.dart';
import 'dish_thumbnail_box.dart';
import 'small_chip.dart';

class OrderItemCard extends StatelessWidget {
  const OrderItemCard({
    required this.dish,
    required this.count,
    required this.price,
    required this.status,
    required this.showStatus,
  });

  final DishModel dish;
  final String count;
  final String price;
  final String status;
  final bool showStatus;

  String _calculatePrice(
      String price, GstAndCommissionProvider gstAndCommission) {
    try {
      // if (gstAndCommission != null && price != null) {
        double? priceWithCommission = double.tryParse(price.toString());
        int gst = int.parse(gstAndCommission.gst.toString());
        double priceWithGst = ((priceWithCommission! * gst) / 100).toDouble() +
            priceWithCommission;
        return priceWithGst.toStringAsFixed(2);
      // }
    } catch (e) {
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
    // print(status);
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
      padding: const EdgeInsets.symmetric(vertical: 5.0),
      child: CountryDataModel != null
          ? Row(
              children: [
                DishThumbnailBox(
                    imagePath: dish.images.isNotEmpty
                        ? dish.images[0]  : '',
                    isVeg: dish.foodType == 'veg' ? true : false,
                    isNonVeg: dish.foodType == 'non-veg' ? true : false),
                const SizedBox(width: 10.0),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      child: Text(
                        dish.productName.camelCase(),
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headline3,
                      ),
                    ),
                    Text(
                      'Supply Starts: ${dish.dishSupplyStartDateTime}',
                      style: const TextStyle(fontSize: 8.0),
                    ),
                    Text(
                      'Supply Ends: ${dish.dishSupplyCloseDateTime}',
                      style: const TextStyle(fontSize: 8.0),
                    ),
                    const SizedBox(height: 5.0),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          'Qty: $count',
                          style: theme.textTheme.headline3!
                              .copyWith(color: kLightColor),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(
                              bottom: 4.0, left: 5.0, right: 5.0),
                          child: Icon(Icons.adjust, size: 5.0),
                        ),
                        Text(
                          '${dish.currency ?? '...'} ${_calculatePrice(dish.priceWithCommission ?? '0', gstAndCommission)}',
                          style: theme.textTheme.headline3!
                              .copyWith(color: kLightColor),
                        ),
                        const Padding(
                          padding: EdgeInsets.only(
                              bottom: 4.0, left: 5.0, right: 5.0),
                          child: Icon(Icons.adjust, size: 5.0),
                        ),
                        if (showStatus)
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
                const SizedBox(width: 5.0),
              ],
            )
          : const Center(
              child: CircularProgressIndicator(),
            ),
    );
  }
}
