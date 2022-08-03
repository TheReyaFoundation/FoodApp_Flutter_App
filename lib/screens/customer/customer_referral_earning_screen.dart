import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../components/referral_earning_card.dart';
import '../../providers/customer_data_provider.dart';

class CustomerReferralEarningScreen extends StatefulWidget {
  const CustomerReferralEarningScreen({required this.customerData});

  final Map<String, dynamic> customerData;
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
