import 'package:flutter/material.dart';

//Production base url
const kApiBaseUrl = 'https://api.fac1world.com';
const kApiHeaders = {
  'X-api-key': 'FUNPXVdIK11wZ1APJpPsD9nk9eTNY9XhwBpY9289',
};

//Dev base url
// const kApiBaseUrl =
//     'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release';
// const kApiHeaders = {
//   'X-api-key': 'TdBMyovpMz7tZlb9i7LVke8oFkCWXLGaxKRRdNke',
// };

const kGoogleApiKey = 'AIzaSyDFVy7OfCfLMP5MseLJr4mBYIzaYYpVwv4';

const kPrimaryColor = Color(0xFFF83C65);
const kSecondaryLabelColor = Color.fromRGBO(147, 159, 174, 1);
const kButtonColor = Color(0xFFF83C65);

const kButtonTextStyle = TextStyle(
  color: Colors.white,
  fontSize: 15.0,
  letterSpacing: 1.5,
);

const kWhiteText = TextStyle(color: Colors.white);
const kWhiteAppBarIconColor = IconThemeData(
  color: Colors.white,
);

const kHeadTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w500,
  fontSize: 20.0,
);
const kPrimaryLabelStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w500,
  fontSize: 16.0,
);
const kSecondaryLabelStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 14.0,
  fontWeight: FontWeight.w500,
  color: Color.fromRGBO(147, 159, 174, 1),
);
const kSmallLabelStyle = TextStyle(
  fontSize: 15.0,
  color: Color.fromRGBO(147, 159, 174, 1),
);
const kSecondaryTextStyle = TextStyle(
    fontFamily: 'Calibre',
    fontSize: 18.0,
    color: Color.fromRGBO(147, 159, 174, 1));

const kInputTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
);

const kInputTextStyleWhite = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
  color: Colors.white,
);

const kInputPrefixTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
  color: Colors.black,
);

const kLinkStyle = TextStyle(
  fontSize: 18.0,
  fontFamily: 'Calibre',
  color: kButtonColor,
);

const kBodyTextStyle = TextStyle(
  fontSize: 18.0,
  fontFamily: 'Calibre',
);

const kUploadBackgroundColor = Color(0x1FFF0000);

const kMenuItemTitleStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 18.0,
  fontWeight: FontWeight.w400,
  color: Colors.black87,
);
const kOrderItemTitleStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 18.0,
  fontWeight: FontWeight.w500,
  color: Colors.black87,
);
const kOrderItemSubtextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 15.0,
  fontWeight: FontWeight.w500,
);

const kMenuItemDetailsStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 15.0,
  color: Colors.black87,
);

const kDashboardHeadingTextStyle = TextStyle(
  fontFamily: 'Calibre-Medium',
  fontSize: 16.0,
  fontWeight: FontWeight.w600,
  letterSpacing: 1.5,
);

const kOptionLinkTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontWeight: FontWeight.w500,
  fontSize: 17.0,
);

const kYellowAccentColor = Color(0xffffa43d);

const kBoxShadow = <BoxShadow>[
  BoxShadow(color: Colors.black12, blurRadius: 10.0, offset: Offset(0.0, 0.75))
];

const kBottomSheetDecoration = BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.only(
        topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0)));

const kBottomSheetRoundedBorder = BorderRadius.only(
    topLeft: Radius.circular(20.0), topRight: Radius.circular(20.0));

const kBlackIconColor = Color(0xff666666);
const kCustomerPrimaryColor = Color(0xfffe772c);
const kRatingIconColor = Color(0xffff9900);

const kDishTitleTextStyle = TextStyle(
  fontFamily: 'Calibre',
  fontSize: 16.0,
  fontWeight: FontWeight.w500,
);
const kSmallTextStyle =
    TextStyle(fontFamily: 'Calibre', fontSize: 13.0, height: 0.9);

const kCustomerSmallHighlightTextStyle = TextStyle(
    fontFamily: 'Calibre',
    fontSize: 15.0,
    fontWeight: FontWeight.w500,
    color: kCustomerPrimaryColor);

const kBoldTextStyle = TextStyle(
    fontFamily: 'Calibre',
    fontSize: 19.0,
    fontWeight: FontWeight.bold,
    color: Colors.blueGrey);
