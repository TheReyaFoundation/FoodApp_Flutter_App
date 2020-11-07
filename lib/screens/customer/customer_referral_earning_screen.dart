import 'package:flutter/material.dart';
import 'package:foodapp_master/components/referral_earning_card.dart';
import 'package:foodapp_master/components/referred_user_card.dart';
import 'package:foodapp_master/models/country_data_model.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/services/referral.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:intl/intl.dart';
import 'package:month_picker_dialog/month_picker_dialog.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

const labelTextStyle = TextStyle(
    fontFamily: 'Calibre', fontWeight: FontWeight.w500, fontSize: 18.0);

class CustomerReferralEarningScreen extends StatefulWidget {
  CustomerReferralEarningScreen({@required this.customerData});

  final Map customerData;
  @override
  _CustomerReferralEarningScreenState createState() =>
      _CustomerReferralEarningScreenState();
}

class _CustomerReferralEarningScreenState
    extends State<CustomerReferralEarningScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(color: Colors.white),
        title: Text(
          'My Referrals'.tr(),
          style: kWhiteText,
        ),
        backgroundColor: kCustomerPrimaryColor,
      ),
      body: ChangeNotifierProvider(
        create: (_) => CustomerDataProvider(),
        child: ReferralEarningCard(
          userType: 'customer',
          userData: widget.customerData,
        ),
      ),
    );
  }
}
