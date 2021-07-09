import 'package:flutter/material.dart';

class OutOfStockText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 90,
          decoration: BoxDecoration(
            color: Colors.grey,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 3,
              ),
              Icon(
                Icons.error_outline,
                size: 12,
                color: Colors.white,
              ),
              SizedBox(
                width: 1,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2.0),
                child: Text(
                  "Out of Stock",
                  style: TextStyle(color: Colors.white, fontSize: 13),
                ),
              ),
              SizedBox(
                width: 3,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
