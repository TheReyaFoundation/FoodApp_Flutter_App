import 'package:flutter/material.dart';
import 'package:foodapp/classes/custom_snack_bar.dart';

class AccountDeletionExplaination extends StatefulWidget {
  final PageController pageController;
  final Function explainationCallback;
  const AccountDeletionExplaination(
      {Key? key,
      required this.pageController,
      required this.explainationCallback})
      : super(key: key);

  @override
  State<AccountDeletionExplaination> createState() =>
      _AccountDeletionExplainationState();
}

class _AccountDeletionExplainationState
    extends State<AccountDeletionExplaination> with WidgetsBindingObserver {
  final TextEditingController explanationController = TextEditingController();

  bool skipExplanation = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 10,
        left: 20,
        right: 20,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 20,
          ),
          const Text(
             "Can you please share to us what was not working? We are fixing bugs as soon as we spot them. If something slipped through our fingers, we'd be so grateful to be aware of it and fix it."),
          const SizedBox(
            height: 20,
          ),
          TextFormField(
            style: const TextStyle(color: Colors.black87, fontSize: 16),
            keyboardType: TextInputType.multiline,
            controller: explanationController,
            decoration: InputDecoration(
              isDense: true,
              hintText: "Your Explanation is entirely optional..",
              hintStyle: const TextStyle(color: Colors.grey, fontSize: 17),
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
            maxLines: 11,
            minLines: 10,
          ),
          const SizedBox(
            height: 40,
          ),
          Center(
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Theme.of(context).primaryColor, fixedSize: Size(MediaQuery.of(context).size.width * 0.5, 50.0)),
              child: Text(skipExplanation ? "Confirm" : "Continue"),
              onPressed: (){
                FocusScope.of(context).requestFocus(FocusNode());
                if (!skipExplanation && explanationController.text.isEmpty) {
                  skipExplanation = true;
                  setState(() {});
                  CustomSnackBar.showSnackBar(
                    context: context,
                    isError: true,
                    text: "Press again to continue"
                  );
                } else {
                  Future.delayed(const Duration(milliseconds: 500), () {
                    widget.explainationCallback(explanationController.text);
                    widget.pageController.animateToPage(2,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeIn);
                  });
                }
              },
            )
          ),
          const SizedBox(
            height: 100,
          ),
        ],
      ),
    );
  }
}
