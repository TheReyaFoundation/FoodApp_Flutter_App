import 'package:flutter/material.dart';
import 'package:foodapp/components/large_button.dart';

import '../../../classes/custom_snack_bar.dart';

class ReasonRadios extends StatefulWidget {
  final PageController pageController;
  final Function reasonCallback;
  const ReasonRadios({
    Key? key,
    required this.pageController,
    required this.reasonCallback,
  }) : super(key: key);

  @override
  State<ReasonRadios> createState() => _ReasonRadiosState();
}

class _ReasonRadiosState extends State<ReasonRadios> {
  int selectedIndex = -1;
  Color selectedColor = Colors.black;
  Color unselectedColor = Colors.black87;
  FocusNode reasonFocusNode = FocusNode();
  TextEditingController otherReason = TextEditingController();
  List<String> reasonsList = ['Something was broken', 'App was not upto the mark', 'I have a privacy concern' , 'Others'];

  nextPage({required String reason}) {
    FocusScope.of(context).requestFocus(FocusNode());

    if (selectedIndex < reasonsList.length - 1 || otherReason.text.isNotEmpty) {
      if (otherReason.text.isNotEmpty) {
        reason += " - ${otherReason.text}";
      }
      widget.reasonCallback(reason);
      Future.delayed(const Duration(milliseconds: 500), () {
        widget.pageController.animateToPage(1,
            duration: const Duration(milliseconds: 250), curve: Curves.easeIn);
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 10,
        left: 15,
        right: 15,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListView.separated(
            itemCount: reasonsList.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              String reason = reasonsList[index];
              bool isSelected = index == selectedIndex;
              return Theme(
                data: Theme.of(context).copyWith(
                  unselectedWidgetColor: unselectedColor,
                  disabledColor: selectedColor,
                ),
                child: RadioListTile(
                  value: index,
                  groupValue: selectedIndex,
                  activeColor: Colors.black,
                  selected: isSelected,
                  contentPadding: EdgeInsets.zero,
                  onChanged: (ind) {
                    if (selectedIndex < 0 ||
                        reasonsList[selectedIndex].contains('Others')) {
                      setState(
                        () => selectedIndex = int.parse(
                          ind.toString(),
                        ),
                      );
                      if (reasonsList[selectedIndex].contains('Others')) {
                        FocusScope.of(context).requestFocus(reasonFocusNode);
                      } else {
                        nextPage(reason: reasonsList[selectedIndex]);
                      }
                    }
                  },
                  title: Text(
                    reason,
                    style: TextStyle(
                      fontSize: 16,
                      color: isSelected ? Colors.black : Colors.black87,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return Padding(
                padding: const EdgeInsets.only(
                  left: 10,
                  right: 10,
                ),
                child: Divider(
                  thickness: 0.5,
                  color: unselectedColor,
                ),
              );
            },
          ),
          AnimatedOpacity(
            opacity: selectedIndex == reasonsList.length - 1 ? 1 : 0,
            curve: Curves.easeIn,
            duration: const Duration(milliseconds: 250),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    // vertical: 10,
                  ),
                  child: TextFormField(
                    focusNode: reasonFocusNode,
                    style: const TextStyle(color: Colors.black87, fontSize: 16),
                    keyboardType: TextInputType.multiline,
                    controller: otherReason,
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: "Please enter your reason...",
                      hintStyle:
                          const TextStyle(color: Colors.grey, fontSize: 17),
                      enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.black87),
                          borderRadius: BorderRadius.circular(25)),
                      border: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.black87),
                          borderRadius: BorderRadius.circular(25)),
                      focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.black87),
                          borderRadius: BorderRadius.circular(25)),
                    ),
                    maxLines: 5,
                    minLines: 5,
                  ),
                ),
                const SizedBox(
                  height: 50,
                ),
                Center(
                  child: LargeButton(
                    onPressed: (){
                      if (otherReason.text.isNotEmpty) {
                        nextPage(reason: "Others");
                      } else {
                        CustomSnackBar.showSnackBar(
                          context: context,
                          isError: true,
                          text: "Please enter your reason"
                        );
                      }
                    },
                    text: "Next",
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}