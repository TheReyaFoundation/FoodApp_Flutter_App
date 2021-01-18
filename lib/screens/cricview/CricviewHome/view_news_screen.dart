import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:foodapp_master/models/circ_view_home_model_news_post.dart';
import 'package:foodapp_master/utilities/size_config.dart';

class ViewNewsScreen extends StatelessWidget {


  // ViewNewsScreen({this.news});
  static String id = "view_news_screen_id";

  @override
  Widget build(BuildContext context) {
    final CircViewHomeModelNewsPost news = ModalRoute.of(context).settings.arguments;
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

                    Text("${news.title}",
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

                    Html(data : "${news.content}",),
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
