
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:url_launcher/url_launcher.dart';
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
      // appBar: AppBar(
      //   title: Text(widget.pageTitle).tr(),
      // ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10.0),
          child: WebView(
            initialUrl: '${widget.url}',

            navigationDelegate: (NavigationRequest request)
            {
              if(Platform.isAndroid){
                print("request $request");
                if (request.url.startsWith("intent://play.app.goo.gl/?link"))
                {
                  print("navigate to playstore but restrict internal navigation");
                  // LaunchApp.openApp(androidPackageName: 'com.android.vending',);
                  try {
                    print("==============try");
                    // launch("market://details?id=" + "com.fac1world.foodapp");
                    launch("https://play.google.com/store/apps/details?id=" + "com.fac1world.foodapp");
                  } on PlatformException catch(e) {
                    print("==============onplatformException");
                    launch("https://play.google.com/store/apps/details?id=" + "com.fac1world.foodapp");
                  }
                  // finally {
                  //   print("==================finally");
                  //   launch("https://play.google.com/store/apps/details?id=" + "com.fac1world.foodapp");
                  // }
                  return NavigationDecision.prevent;
                }
              }
              return NavigationDecision.navigate;
            },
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

