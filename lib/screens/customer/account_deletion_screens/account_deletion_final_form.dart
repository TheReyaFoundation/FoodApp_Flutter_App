import 'package:flutter/material.dart';
import 'package:foodapp/classes/custom_snack_bar.dart';

class AccountDeletionFinalForm extends StatefulWidget {
  final PageController pageController;
  final Function finalFormCallback;
  const AccountDeletionFinalForm({
    Key? key,
    required this.pageController,
    required this.finalFormCallback,
  }) : super(key: key);

  @override
  State<AccountDeletionFinalForm> createState() =>
      _AccountDeletionFinalFormState();
}

class _AccountDeletionFinalFormState extends State<AccountDeletionFinalForm> {
  bool selectedCheckBox = false;
  Color selectedColor = Colors.black;
  Color unselectedColor = Colors.black87;
  // List<String> pointers = [];
  // String pointer1 = '';
  // String pointer2 = '';
  // String pointer3 = '';
  List<String> pointers = [
    "Your account deletion would take up to 15 days from our servers",
    "Your present orders, order history, addresses, personal and basic information all will be permanently deleted from our servers and cannot be retrieved again",
    "If you have any issues or queries, please reach out support@fac1world.com"
  ];

  // @override
  // void didChangeDependencies() {
  //   _assignPointers();
  //   super.didChangeDependencies();
  // }

  // _assignPointers() {
  //   pointers.clear();
  //   pointer1 =
  //       AppLocalizations.of(context)!.deleteProfileScreen3TAndCTerm1;
  //   pointer2 = AppLocalizations.of(context)!.deleteProfileScreen3TAndCTerm2;
  //   pointer3 =
  //       AppLocalizations.of(context)!.deleteProfileScreen3TAndCTerm3;
  //   pointers.add(pointer1);
  //   pointers.add(pointer2);
  //   pointers.add(pointer3);
  // }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(
            top: 10,
            left: 15,
            right: 15,
          ),
          child: Column(
            children: [
              const Text(
                "Sorry to see you go. Please accept the below terms and conditions.",
                style: TextStyle(
                  fontSize: 17,
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (String pointer in pointers) ...[
                    Text(
                      "- $pointer.",
                      style: const TextStyle(fontSize: 15),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                  ],
                  // GestureDetector(
                  //   onTap: () {
                  //     // String storeSubsPage = Platform.isIOS
                  //     //     ? "https://apps.apple.com/account/subscriptions"
                  //     //     : "https://play.google.com/store/account/subscriptions";
                  //     // to open direct plan in play store:
                  //     //  https://play.google.com/store/account/subscriptions?sku=pro.monthly.testsku&package=com.nispand.com
                  //     // launchWebsite(url: storeSubsPage);
                  //   },
                  //   child: Padding(
                  //     padding: EdgeInsets.symmetric(
                  //       horizontal: 2,
                  //     ),
                  //     child: Text(
                  //       "* Please make sure you cancel your subscription from Store as well. Click here to cancel.",
                  //       style: TextStyle(fontSize: 15),
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(
                    height: 8,
                  ),
                ],
              ),
              const SizedBox(
                height: 15,
              ),
              Theme(
                data: Theme.of(context).copyWith(
                  unselectedWidgetColor: unselectedColor,
                  disabledColor: selectedColor,
                ),
                child: CheckboxListTile(
                  value: selectedCheckBox,
                  onChanged: (toggled) {
                    selectedCheckBox = toggled ?? false;
                    setState(() {});
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(
                    "Yes, I accept all the terms and conditions",
                    style: TextStyle(
                      fontSize: 15,
                      color: selectedCheckBox ? selectedColor : unselectedColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(
                height: 50,
              ),
              // BigButton(
              //   text: AppLocalizations.of(context)!.deleteProfileScreen3ConfirmBtn,
              //   enabled: true,
              //   pWidth: SizeConfig.screenWidth * 0.5,
              //   onPress: () async {
              //     if (selectedCheckBox) {
              //       // Future.delayed(const Duration(milliseconds: 500), () {
              //       //   widget.pageController.animateToPage(0,
              //       //       duration: const Duration(milliseconds: 250),
              //       //       curve: Curves.easeIn);
              //       // });

              //       await showDialog(
              //           context: context,
              //           builder: (context) {
              //             return YesNoDialog(
              //               title: AppLocalizations.of(context)!.deleteProfileScreen3DialogTitle,
              //               description:
              //                   AppLocalizations.of(context)!.deleteProfileScreen3TrailingTxt,
              //               function: () async {
              //                 Navigator.pop(context);
              //                 widget.finalFormCallback();
              //               },
              //             );
              //           });
              //     } else {
              //       ShowSnackBar().showSnackBar(
              //         context,
              //         AppLocalizations.of(context)!.deleteProfileScreen3CheckBoxSnackbar,
              //         duration: const Duration(seconds: 1),
              //         noAction: true,
              //       );
              //     }
              //   },
              //   arrangeExpanded: false,
              // ),
              Center(
                child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, fixedSize: Size(MediaQuery.of(context).size.width * 0.5, 50.0)),
                child: const Text("Confirm deletion"),
                onPressed: () async {
                  if (selectedCheckBox) {
                    await showDialog(
                      
                        context: context,
                        builder: (context) {
                          return AlertDialog(
      title: const Text('Are You Sure?'),
      content: SingleChildScrollView(
        child: ListBody(
          children: const <Widget> [
            Text(
                    'You will permanently lose all your data and profile info. After this, there is no turning back.')
                ,
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(
          child: const Text('Cancel'),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
         TextButton(
          child: const Text('Confirm'),
          onPressed: () {
            Navigator.pop(context);
            widget.finalFormCallback();
          },
        ),
      ],
    );
                        });
                  } else {
                    CustomSnackBar.showSnackBar(
                      context: context,
                      isError: true,
                      text: "Please, select the checkbox"
                    );
                  }
                }
            )
              ),
              const SizedBox(
                height: 35,
              ),
              Text(
                "You will permanently lose all your data and profile info. After this, there is no turning back.",
                style: TextStyle(fontSize: 15, color: unselectedColor),
              ),
            ],
          ),
        )
      ],
    );
  }
}
