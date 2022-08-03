import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../utilities/constants.dart';

class CustomDivider extends StatelessWidget {
  const CustomDivider({
    Key? key,
    required this.screenSize,
  }) : super(key: key);

  final Size screenSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Divider(
            thickness: 2,
            color: Colors.deepOrange.withOpacity(0.45),
          ),
        ),
        SizedBox(width: screenSize.width * 0.05),
        Text('OR'.tr(),
            style:
                theme.textTheme.headline2!.copyWith(color: kChefPrimaryColor)),
        SizedBox(width: screenSize.width * 0.05),
        Expanded(
          child: Divider(
            thickness: 2,
            color: Colors.deepOrange.withOpacity(0.45),
          ),
        ),
      ],
    );
  }
}
