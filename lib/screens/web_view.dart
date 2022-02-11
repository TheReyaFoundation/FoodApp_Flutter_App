import 'package:flutter/material.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:easy_localization/easy_localization.dart';

class WebViewScreen extends StatefulWidget {
  final String pageTitle;
  final String url;
  const WebViewScreen({Key key, this.pageTitle, this.url}) : super(key: key);

  @override
  _WebViewScreenState createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  bool _loading = true;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.pageTitle).tr(),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: WebView(
            initialUrl: '${widget.url}',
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

