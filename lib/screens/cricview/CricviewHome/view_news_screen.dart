import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/utilities/size_config.dart';
import 'dart:io' show Platform;
import 'package:url_launcher/url_launcher.dart';

class ViewNewsScreen extends StatelessWidget {


  // ViewNewsScreen({this.news});
  static String id = "view_news_screen_id";

  _launchURL(String url) async {
    if (Platform.isIOS) {
      if (await canLaunch('youtube://$url')) {
        await launch('youtube://$url', forceSafariVC: false);
      } else {
        if (await canLaunch(
            'https://$url')) {
          await launch(
              'https://$url');
        } else {
          print('Could not launch $url');
        }
      }
    } else {
      if (await canLaunch(url)) {
        await launch(url);
      } else {
        print('Could not launch $url');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final CircViewHomeModelNewsPost news = ModalRoute.of(context).settings.arguments;
    // print('*****40');print(String.fromCharCodes(Runes(news.title)));
    // print('*****15');print(news.content); //.replaceAll(RegExp(r'Â'),'')}
    SizeConfig().init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text("News"),
      ),
      body: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: SizeConfig.screenWidth,
                height: SizeConfig.blockSizeVertical * 30,
                color: Colors.black,
                child: Image.network("${news.urlToImage}",fit: BoxFit.fill,),
              ),

              Container(
                margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 10,),

                    Text(String.fromCharCodes(Runes("${news.title.replaceAll(RegExp(r'Â'),'')}".toString())),
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: SizeConfig.blockSizeVertical * 2.5
                      ),),

                    SizedBox(height: 15,),

                    Text("Description",
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: SizeConfig.blockSizeVertical * 2.5
                      ),),

                    Html(data : "${news.content.replaceAll(RegExp(r'Â'),'')}",
                      onLinkTap: (String url){
                      print('80****'+url);
                      _launchURL(url);
                      },
                    ),
                  ],
                ),
              )


            ],
          ),
        ),
      ),
    );
  }
}
