import 'package:foodapp_master/classes/steps_tab.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefJoinTabs {
  List<StepTab> tabs = [
    StepTab(
      stepNumber: '1',
      stepTitle: 'BASIC DETAILS'.tr(),
    ),
    StepTab(
      stepNumber: '2',
      stepTitle: 'ADD ADDRESS'.tr(),
    ),
    // StepTab(
    //   stepNumber: '3',
    //   stepTitle: 'ADD DOCUMENTS'.tr(),
    // ),
    // StepTab(
    //   stepNumber: '4',
    //   stepTitle: 'ADD BANK DETAILS'.tr(),
    // ),
  ];
}
