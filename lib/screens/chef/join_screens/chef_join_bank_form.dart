// import 'dart:convert';
//
// import 'package:flutter/material.dart';
// import 'package:foodapp_master/components/large_button.dart';
// import 'package:foodapp_master/components/show_message.dart';
// import 'package:foodapp_master/models/user_model.dart';
// import 'package:foodapp_master/screens/chef/chef_main_screen.dart';
// import 'package:foodapp_master/services/auth.dart';
// import 'package:foodapp_master/services/user_account.dart';
// import 'package:foodapp_master/services/user_data.dart';
// import 'package:foodapp_master/utilities/banks.dart';
// import 'package:foodapp_master/utilities/constants.dart';
// import 'package:foodapp_master/utilities/input_decoration_style.dart';
// import 'package:modal_progress_hud/modal_progress_hud.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:easy_localization/easy_localization.dart';
//
// // ignore: must_be_immutable
// class ChefJoinBankForm extends StatefulWidget {
//   ChefJoinBankForm(
//       {@required this.tabController,
//       @required this.phoneNumber,
//       this.isCustomer});
//
//   final TabController tabController;
//   final String phoneNumber;
//   final bool isCustomer;
//
//   @override
//   _ChefJoinBankFormState createState() => _ChefJoinBankFormState();
// }
//
// class _ChefJoinBankFormState extends State<ChefJoinBankForm> {
//   final _bankFormKey = GlobalKey<FormState>();
//   bool _loading = false;
//   bool isCompleted;
//   String _bankName;
//   String _accountNumber;
//   String _IFSCCode;
//   String _message;
//
//   Widget _buildSelectBankInput() {
//     return ButtonTheme(
//       child: DropdownButton(
//         hint: Text('Select Bank'),
//         underline: Divider(
//           height: 0.0,
//           thickness: 1.0,
//           color: Colors.black38,
//         ),
//         isExpanded: true,
//         style: TextStyle(
//             fontFamily: 'Calibre', fontSize: 20.0, color: Colors.black),
//         value: _bankName,
//         onChanged: (value) {
//           setState(() {
//             _bankName = value;
//             // // print(_bankName);
//           });
//         },
//         items: List.generate(
//           kBankList.length,
//           (index) => DropdownMenuItem<String>(
//             value: kBankList[index],
//             child: Text(
//               '''${kBankList[index]}''',
//               overflow: TextOverflow.ellipsis,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Widget _buildSelectBankInput() {
//   //   return TextFormField(
//   //     style: kInputTextStyle,
//   //     decoration: InputStyle.textFieldStyle(
//   //         labelTextStr: "Select Bank", hintTextStr: "Select Bank"),
//   //     onSaved: (value) {
//   //       setState(() {
//   //         _bankName = value;
//   //       });
//   //     },
//   //   );
//   // }
//
//   Widget _buildAccountNumber() {
//     return TextFormField(
//       obscureText: true,
//       style: kInputTextStyle,
//       decoration: InputStyle.textFieldStyle(
//           labelTextStr: "Account Number", hintTextStr: "Account Number"),
//       keyboardType: TextInputType.number,
//       onChanged: (value) {
//         setState(() {
//           _accountNumber = value;
//         });
//       },
//       onSaved: (value) {
//         setState(() {
//           _accountNumber = value;
//         });
//       },
//     );
//   }
//
//   Widget _buildConfirmAccountNumber() {
//     return TextFormField(
//       style: kInputTextStyle,
//       validator: (value) {
//         if (_accountNumber != null) {
//           if (value.isEmpty) {
//             return 'Please confirm account number';
//           }
//           if (value != _accountNumber) {
//             return 'Account number does not match';
//           }
//           return null;
//         }
//         return null;
//       },
//       decoration: InputStyle.textFieldStyle(
//           labelTextStr: "Confirm Account Number",
//           hintTextStr: "Confirm Account Number"),
//       keyboardType: TextInputType.number,
//       onSaved: (value) {
//         setState(() {
//           _accountNumber = value;
//         });
//       },
//     );
//   }
//
//   Widget _buildIFSCCodeInput() {
//     return TextFormField(
//       style: kInputTextStyle,
//       decoration: InputStyle.textFieldStyle(
//         labelTextStr: "IFSC Code",
//         hintTextStr: "IFSC Code",
//       ),
//       onSaved: (value) {
//         setState(() {
//           _IFSCCode = value;
//         });
//       },
//     );
//   }
//
//   Future<void> _showNoticeDialog({context, bool isSkip}) async {
//     return showDialog<void>(
//       context: context,
//       barrierDismissible: false, // user must tap button!
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Text('Confirm Registration'),
//           content: SingleChildScrollView(
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
//               decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(10),
//                   color: Colors.blueGrey),
//               child: Text(
//                 'Submit FSSAI registration details within two weeks at info@fackitchen.com to become a confirmed Chef!',
//                 textAlign: TextAlign.center,
//                 style: TextStyle(
//                   fontFamily: 'Calibre',
//                   fontSize: 15.0,
//                   fontWeight: FontWeight.w500,
//                   color: Colors.white,
//                 ),
//               ).tr(),
//             ),
//           ),
//           actions: <Widget>[
//             TextButton(
//               child: Text('Cancel'),
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//             ),
//             TextButton(
//               child: Text('Register'),
//               onPressed: () async {
//                 Navigator.of(context).pop();
//                 if (isSkip) {
//                   _skip();
//                 } else {
//                   SharedPreferences prefs =
//                       await SharedPreferences.getInstance();
//                   Map userJoinBankData = {
//                     'bankname': _bankName,
//                     'accountNumber': _accountNumber,
//                     'ifsc_code': _IFSCCode,
//                   };
//                   prefs.setString(
//                       'userJoinBankData', jsonEncode(userJoinBankData));
//                   // // print(widget.isCustomer);
//                   if (widget.isCustomer == true) {
//                     // // print('converting customer');
//                     _convertToChef();
//                   } else {
//                     // // print('new chef');
//                     _registerChef();
//                   }
//                 }
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   Widget _buildSubmitButton(context) {
//     return LargeButton(
//       onPressed: () async {
//         if (_bankFormKey.currentState.validate()) {
//           _bankFormKey.currentState.save();
//           _showNoticeDialog(context: context, isSkip: false);
//
//           // SharedPreferences prefs = await SharedPreferences.getInstance();
//           // Map userJoinBankData = {
//           //   'bankname': _bankName,
//           //   'accountNumber': _accountNumber,
//           //   'ifsc_code': _IFSCCode,
//           // };
//           // prefs.setString('userJoinBankData', jsonEncode(userJoinBankData));
//           // // // print(widget.isCustomer);
//           // if (widget.isCustomer == true) {
//           //   // // print('converting customer');
//           //   _convertToChef();
//           // } else {
//           //   // // print('new chef');
//           //   _registerChef();
//           // }
//         }
//       },
//       text: 'SUBMIT',
//     );
//   }
//
//   _registerChef() async {
//     setState(() {
//       _loading = true;
//     });
//     var chefRegister = await UserAccount().registerChef();
//     setState(() {
//       _loading = false;
//     });
//     if (chefRegister == true) {
//       //get user data
//       UserModel userData =
//           await UserData().getChefData(phoneNumber: '${widget.phoneNumber}');
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       prefs.setString('userPhone', userData.user.phoneNumber);
//       prefs.setString('userId', userData.user.userId);
//       prefs.setString('userEmail', userData.user.email);
//       // prefs.setString('customerPhone', userData.user.phoneNumber);
//       // prefs.setString('customerId', userData.user.userId);
//       // prefs.setString('customerEmail', userData.user.email);
//
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) {
//           return ChefHomeScreen();
//         }),
//       );
//     } else {
//       setState(() {
//         _message = 'Something went wrong, please check the forms & try again';
//       });
//       // // print('Something went wrong, please try again');
//     }
//   }
//
//   _convertToChef() async {
//     setState(() {
//       _loading = true;
//     });
//     //get user data
//
//     Map userData =
//         await UserData().getCustomerData(phoneNumber: '${widget.phoneNumber}');
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     String customerId = userData['User']['userId'];
//     String customerPhone = userData['User']['phoneNumber'];
//     String customerEmail = userData['User']['email'];
//     var chefRegister = await UserAccount().convertToChef(customerId);
//     setState(() {
//       _loading = false;
//     });
//     if (chefRegister == true) {
//       SharedPreferences prefs = await SharedPreferences.getInstance();
//       prefs.setString('userPhone', customerPhone);
//       prefs.setString('userId', customerId);
//       prefs.setString('userEmail', customerEmail);
//       Navigator.push(
//         context,
//         MaterialPageRoute(builder: (context) {
//           return ChefHomeScreen();
//         }),
//       );
//     } else {
//       setState(() {
//         _message = 'Something went wrong, please check the forms & try again';
//       });
//       // // print('Something went wrong, please try again');
//     }
//   }
//
//   void _skip() async {
//     setState(() {
//       _loading = true;
//     });
//     SharedPreferences prefs = await SharedPreferences.getInstance();
//     Map userJoinBankData = {
//       'bankname': _bankName,
//       'accountNumber': _accountNumber,
//       'ifsc_code': _IFSCCode,
//     };
//     prefs.setString('userJoinBankData', jsonEncode(userJoinBankData));
//     // // print(widget.isCustomer);
//     if (widget.isCustomer == true) {
//       // // print('converting customer');
//       _convertToChef();
//     } else {
//       // // print('new chef');
//       _registerChef();
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final double pWidth = MediaQuery.of(context).size.width;
//     return ModalProgressHUD(
//       inAsyncCall: _loading,
//       child: Column(
//         children: [
//           Expanded(
//             child: SingleChildScrollView(
//               child: Container(
//                 padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
//                 width: double.infinity,
//                 child: Form(
//                   key: _bankFormKey,
//                   child: Column(
//                     children: [
//                       _buildSelectBankInput(),
//                       SizedBox(height: 25.0),
//                       _buildAccountNumber(),
//                       SizedBox(height: 25.0),
//                       _buildConfirmAccountNumber(),
//                       SizedBox(height: 25.0),
//                       _buildIFSCCodeInput(),
//                       // SizedBox(height: 30.0),
//                       // bank submit button
//                       // _buildSubmitButton(),
//                       SizedBox(
//                         height: 25.0,
//                       ),
//
//                       ShowMessage(
//                         message: _message,
//                         isError: true,
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           SizedBox(height: 5.0),
//           Container(
//             padding: EdgeInsets.symmetric(horizontal: 20.0),
//             child: Column(
//               children: [
//                 _buildSubmitButton(context),
//                 SizedBox(width: 5.0),
//                 FlatButton(
//                     onPressed: () {
//                       _showNoticeDialog(context: context, isSkip: true);
//                     },
//                     child: Text('SKIP & SUBMIT'))
//               ],
//             ),
//           ),
//           SizedBox(height: 15.0),
//         ],
//       ),
//     );
//   }
// }
