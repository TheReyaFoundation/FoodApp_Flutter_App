import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/location_search.dart';
import 'package:foodapp_master/utilities/constants.dart';

class DishSearchHeader extends StatelessWidget {
  DishSearchHeader(
      {@required this.customerAddress,
      @required this.onSearch,
      this.onLocationChanged,
      this.onVoiceSearch});
  final String customerAddress;
  final Function(String value) onSearch;
  final Function onLocationChanged;
  final Function onVoiceSearch;

  TextField _buildSearchInput() {
    return TextField(
      style: kInputTextStyle,
      decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 15.0),
          hintText: 'Search',
          prefixIcon: GestureDetector(
            onTap: onVoiceSearch,
            child: Icon(
              Icons.search,
              color: kBlackIconColor,
            ),
          ),
          suffixIcon: Icon(
            Icons.keyboard_voice,
            color: kBlackIconColor,
          ),
          border: InputBorder.none),
      onChanged: onSearch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Stack(
        overflow: Overflow.visible,
        children: [
          Container(
            width: screenSize.width,
            color: kCustomerPrimaryColor,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                    top: 20.0, right: 20.0, bottom: 50.0, left: 20.0),
                child: Row(
                  children: [
                    Container(
                      width: 50.0,
                      child: Image.asset('assets/images/logo-white@3x.png'),
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: onLocationChanged,
                      child: Text(
                        customerAddress ?? 'loading',
                        style: TextStyle(
                          fontFamily: 'Calibre',
                          fontSize: 18.0,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(width: 5.0),
                    Padding(
                      padding: EdgeInsets.only(bottom: 5.0),
                      child: Icon(
                        Icons.location_on,
                        color: Colors.white,
                      ),
                    ),
                    // SizedBox(width: 20.0),
                    // Icon(
                    //   Icons.menu,
                    //   color: Colors.white,
                    //   size: 30.0,
                    // ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            width: screenSize.width,
            bottom: -30.0,
            child: Card(
              elevation: 6.0,
              margin: EdgeInsets.symmetric(horizontal: 20.0),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 10.0),
                child: _buildSearchInput(),
              ),
            ),
          )
        ],
      ),
    );
  }
}
