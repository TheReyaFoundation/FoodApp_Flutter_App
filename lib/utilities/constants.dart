import 'package:flutter/material.dart';

// Production base url
const kApiBaseUrl = 'https://api.fac1world.com';
const kApiHeaders = {
  'X-api-key': 'FUNPXVdIK11wZ1APJpPsD9nk9eTNY9XhwBpY9289',
};
//
// Dev base url
//
// const kApiBaseUrl = 'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release';
// const kApiHeaders = {
//   'X-api-key': 'TdBMyovpMz7tZlb9i7LVke8oFkCWXLGaxKRRdNke',
// };

const kGoogleApiKey = 'AIzaSyAx3jZLohU8326U7EuYegX6LnZpkCiLEFk';
const razorPayLiveKey = 'rzp_live_6sNP2CzTwYhLOG';
// const razorPayLiveKey = 'rzp_live_q1XrUfxKIDaSCC';

const kGoogleAppLink =
    'https://play.google.com/store/apps/details?id=com.nexgen.cricview';
const kAppStore =
    'https://apps.apple.com/us/app/cricviewapp/id1554457039?ign-mpt=uo%3D2';

const kChefPrimaryColor = Color.fromRGBO(201, 16, 90, 1);
const kCustomerPrimaryColor = Color.fromRGBO(71, 17, 74, 1);

const kLightColor = Color.fromRGBO(147, 159, 174, 1);
const kButtonColor = Color.fromRGBO(193, 18, 97, 1);
const kUploadBackgroundColor = Color(0x1FFF0000);

const kRatingIconColor = Color(0xffff9900);

const kBoxShadow = <BoxShadow>[
  BoxShadow(color: Colors.black12, blurRadius: 10.0, offset: Offset(0.0, 0.75))
];
const kInputTextStyle = TextStyle(
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
);

const int userTypeBuyer = 0;
const int userTypeSeller = 1;

String createReviewUrl = "$kApiBaseUrl/createreview?appId=cricview_ecom";

String getReviewForProductId(String productId) =>
    kApiBaseUrl + "/getReviewByProductId/$productId?appId=cricview_ecom";

String updateCourierStatus(String orderId) =>
    kApiBaseUrl + "/order/updateOrder/$orderId?appId=cricview_ecom";
