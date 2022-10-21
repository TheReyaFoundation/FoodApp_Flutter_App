import 'package:flutter/material.dart';

// Production base url
// const kApiBaseUrl = 'https://k2il42a482.execute-api.us-east-1.amazonaws.com/prod';
const kApiBaseUrl = 'https://dev.fac1world.com';
// const kApiBaseUrl = 'https://3yvzxjaofd.execute-api.ap-south-1.amazonaws.com/dev';
const kApiHeaders = {
  'X-api-key': 'FUNPXVdIK11wZ1APJpPsD9nk9eTNY9XhwBpY9289',
};
// const kApiHeaders = {
//   'X-api-key': 'HeBeKI1M7T4MY0mpZZJkh9vFnrW8O90783uG01P8',
// };


/* if change from prod to dev
go to file order.dart and change function consumerOrders()
in accordance with comments mentioned in order.dart file

upload_s3.dart file uploadFile() function also needed to be changed according to comments mentioned

postDataForImageUpload() function in network_helper.dart is added for prod purpose image upload only

go to file provide_image.dart getImageUrl() function change according to dev or prod

 */

// Dev base url
// const kApiBaseUrl =
//     'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release';
// const kApiHeaders = {
//   'X-api-key': 'TdBMyovpMz7tZlb9i7LVke8oFkCWXLGaxKRRdNke',
// };

const kGoogleApiKey = 'AIzaSyDFVy7OfCfLMP5MseLJr4mBYIzaYYpVwv4';
const razorPayLiveKey = 'rzp_live_6sNP2CzTwYhLOG';

const kChefPrimaryColor = Color(0xFFF83C65);
const kCustomerPrimaryColor = Color(0xfffe772c);

const kLightColor = Color.fromRGBO(147, 159, 174, 1);
const kButtonColor = Color(0xFFF83C65);
const kUploadBackgroundColor = Color(0x1FFF0000);

const kRatingIconColor = Color(0xffff9900);

const kBoxShadow = <BoxShadow>[
  BoxShadow(color: Colors.black12, blurRadius: 10.0, offset: Offset(0.0, 0.75))
];
const kInputTextStyle = TextStyle(
  fontSize: 20.0,
  fontWeight: FontWeight.w500,
);
