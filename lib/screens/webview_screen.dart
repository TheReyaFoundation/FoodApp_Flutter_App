import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewScreen extends StatelessWidget {

  final String url;
  WebviewScreen(this.url);

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Container(
            margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
            child: Image.asset("assets/icons/logo.png",height: 30,)),
      ),
      body: WebView(
        initialUrl: '$url',
      ),
    );
  }
}
