// import 'package:flutter/material.dart';
//
// class OrderCountButton extends StatelessWidget {
//   OrderCountButton({
//     @required this.value,
//     this.suffixText,
//     @required this.onIncrease,
//     @required this.onDecrease,
//   });
//   final int value;
//   final String suffixText;
//   final Function onIncrease;
//   final Function onDecrease;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//           color: Colors.white,
//           border: Border.all(width: 0.5),
//           borderRadius: BorderRadius.circular(5.0)),
//       child: Row(
//         children: [
//           InkWell(
//             onTap: onDecrease,
//             child: Container(
//               padding: EdgeInsets.all(4.0),
//               child: Icon(
//                 Icons.remove,
//                 size: 16.0,
//                 color: Colors.red,
//               ),
//             ),
//           ),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
//             decoration: BoxDecoration(
//                 border: Border.symmetric(horizontal: BorderSide(width: 0.5))),
//             child: Text(
//               '${value.toString()} ${suffixText ?? ''}',
//               style: TextStyle(fontWeight: FontWeight.w500),
//             ),
//           ),
//           InkWell(
//             onTap: onIncrease,
//             child: Container(
//               padding: EdgeInsets.all(4.0),
//               child: Icon(
//                 Icons.add,
//                 size: 16.0,
//                 color: Colors.green,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/utilities/cart_data.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';

class OrderCountButton extends StatefulWidget {
  OrderCountButton({@required this.dish});
  final DishModel dish;
  @override
  _OrderCountButtonState createState() => _OrderCountButtonState();
}

class _OrderCountButtonState extends State<OrderCountButton> {
  @override
  void initState() {
    super.initState();
  }

  // void _setCart() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   prefs.setString('cart', '');
  // }

  void _addToCart(dish) {
    context.read<CartData>().addToCart(dish: dish);
    // setState(() {
    //   _count++;
    // });
  }

  void _removeFromCart(dish) {
    context.read<CartData>().removeFromCart(dish: dish);
    // if (_count > 0) {
    //   setState(() {
    //     _count--;
    //   });
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(width: 0.5),
          borderRadius: BorderRadius.circular(5.0)),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              _removeFromCart(widget.dish);
            },
            child: Container(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.remove,
                size: 16.0,
                color: Colors.red,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
            decoration: BoxDecoration(
                border: Border.symmetric(horizontal: BorderSide(width: 0.5))),
            child: Consumer<CartData>(
              builder: (context, cartData, child) {
                Map cart = cartData.savedCart;
                if (cart.containsKey(widget.dish.productOfferingId)) {
                  return Text(
                    '${cart[widget.dish.productOfferingId]['count']}',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  );
                } else {
                  return Text('0');
                }
              },
            ),
          ),
          InkWell(
            onTap: () {
              _addToCart(widget.dish);
            },
            child: Container(
              padding: EdgeInsets.all(4.0),
              child: Icon(
                Icons.add,
                size: 16.0,
                color: Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
