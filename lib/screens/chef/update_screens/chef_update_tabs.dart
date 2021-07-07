import 'package:cricview/classes/steps_tab.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefUpdateTabs {
  List<StepTab> tabs = [
    StepTab(
      stepNumber: '1',
      stepTitle: 'UPDATE BANK DETAILS'.tr(),
    ),
    StepTab(
      stepNumber: '2',
      stepTitle: 'UPDATE DOCUMENTS'.tr(),
    ),
    StepTab(
      stepNumber: '3',
      stepTitle: 'BASIC DETAILS'.tr(),
    ),
    StepTab(
      stepNumber: '4',
      stepTitle: 'UPDATE ADDRESS'.tr(),
    ),
  ];
}

class CustomerUpdateTabs {
  List<StepTab> tabs = [
    StepTab(
      stepNumber: '1',
      stepTitle: 'BASIC DETAILS'.tr(),
    ),
    StepTab(
      stepNumber: '2',
      stepTitle: 'UPDATE BANK DETAILS'.tr(),
    ),
    StepTab(
      stepNumber: '3',
      stepTitle: 'UPDATE ADDRESS'.tr(),
    ),
  ];
}
