import 'package:flutter/material.dart';

class VegNonVegIcon extends StatelessWidget {
  const VegNonVegIcon({super.key, this.isVeg, this.isNonVeg});
  final bool? isVeg;
  final bool? isNonVeg;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
            width: 2, color: isVeg == true ? Colors.green : Colors.red),
      ),
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: isVeg == true ? Colors.green : Colors.red,
        ),
      ),
    );
  }
}
