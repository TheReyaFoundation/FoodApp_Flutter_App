import 'package:flutter/material.dart';
import 'package:strings/strings.dart';

class Return extends StatefulWidget {
  @override
  _ReturnState createState() => _ReturnState();
}

class _ReturnState extends State<Return> {

  int _radioValue = 0;

  void _handleRadioValueChange(int value) {
    setState(() {
      _radioValue = value;

      switch (_radioValue) {
        case 0:
          break;
        case 1:
          break;
        case 2:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double blockHeight = MediaQuery.of(context).size.height / 100;
    return Scaffold(
      appBar: AppBar(
        title: Text('History'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Container(
                    height: screenSize.height / 8,
                    width: screenSize.width / 3.5,
                    child: Image.asset(
                      'assets/images/no-dish-image-customer.png',
                      fit: BoxFit.fill,
                    )),
                SizedBox(
                  width: blockHeight * 1.5,
                ),
                Container(
                  height: screenSize.height / 8,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        camelize('Product Name'),
                        style: TextStyle(
                          fontSize: blockHeight * 3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            thickness: 2,
          ),
          Container(
            height: blockHeight * 60,
            child: ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Why are you returning this Product?',
                    style: TextStyle(
                      fontSize: blockHeight * 2.8,
                      color: Colors.black,
                    ),),
                ),
                Row(
                  children: [
                    Radio(
                      value: 0,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Bought by Mistake',
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 1,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Better Price Available'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 2,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Performance Issues'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 3,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Product not useful'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 4,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Damaged Product, but Shipping is ok'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 5,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Item Arrived to late'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 6,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Missing Parts or accessories'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 7,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Both product and and Shipping box damaged'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 8,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Wrong item sent'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 9,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Item defective or doesn\'t work'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 10,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'I didn\'t buy it'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 11,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'No longer needed'
                    ),
                  ],
                ),
                Row(
                  children: [
                    Radio(
                      value: 12,
                      groupValue: _radioValue,
                      onChanged: _handleRadioValueChange,
                    ),
                    Text(
                        'Inaccurate description'
                    ),
                  ],
                ),
              ],
            ),
          ),
          Builder(
            builder: (BuildContext context) {
              return Padding(
                padding: const EdgeInsets.all(10.0),
                child: Center(
                  child: GestureDetector(
                    onTap: (){
                      final snackBar = SnackBar(content: Text('Service not available yet'));
                      Scaffold.of(context).showSnackBar(snackBar);
                    },
                    child: Container(
                      height: blockHeight * 7,
                      width: screenSize.width/1.2,
                      child: Center(
                        child: Text(
                          'CONTINUE',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: blockHeight*3
                          ),
                        ),
                      ),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(71, 17, 74,1),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
