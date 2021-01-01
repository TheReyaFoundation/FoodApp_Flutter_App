import 'package:flutter/material.dart';
import 'package:foodapp_master/components/referral_earning_card.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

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
        title: Text(
          'My Referrals'.tr(),
        ),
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
