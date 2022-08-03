import 'package:flutter/material.dart';

class ItemDetails extends StatelessWidget {
  const ItemDetails({
    Key? key,
    required this.orderData,
    required this.dishId,
  }) : super(key: key);

  final Map orderData;
  final String dishId;

  Color _getColor(var itemStatus) {
    if (itemStatus == 'picked') {
      return Colors.grey;
    } else {
      return Colors.cyan;
    }
  }

  TextDecoration? _getDecoration(var itemStatus) {
    return itemStatus == 'picked' ? TextDecoration.lineThrough : null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var orderItem = orderData['productOfferingIds'][dishId];
    var itemName = orderItem['dishName'];
    var itemStatus = orderItem['orderStatus'];
    var itemCount = orderItem['count'];
    var isHomeDelivery = orderItem['isHomeDelivery'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '$itemName',
              style: theme.textTheme.headline3!.copyWith(
                color: _getColor(itemStatus),
                decoration: _getDecoration(itemStatus),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Text(
              'Count: $itemCount ',
              style: theme.textTheme.headline4!.copyWith(
                color: _getColor(itemStatus),
                decoration: _getDecoration(itemStatus),
              ),
            ),
            Text(
              '| ${isHomeDelivery == 'true' ? 'Home Delivery' : 'Pickup'}',
              style: theme.textTheme.headline4!.copyWith(
                color: _getColor(itemStatus),
                decoration: _getDecoration(itemStatus),
              ),
            )
          ],
        ),
        const SizedBox(height: 8.0),
      ],
    );
  }
}
