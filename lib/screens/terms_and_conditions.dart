import 'package:flutter/material.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsAndConditions extends StatefulWidget {
  @override
  _TermsAndConditionsState createState() => _TermsAndConditionsState();
}

class _TermsAndConditionsState extends State<TermsAndConditions> {
  bool _loading = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Term\'s & Conditions'),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: WebView(
            initialUrl: 'https://fac1world.com/terms-and-conditions.html',
            onPageFinished: (data) {
              setState(() {
                _loading = false;
              });
            },
          ),
        ),
      ),
    );
  }
}
