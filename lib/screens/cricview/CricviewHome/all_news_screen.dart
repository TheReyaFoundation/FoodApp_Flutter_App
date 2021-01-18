import 'package:flutter/material.dart';
import 'package:foodapp_master/models/circ_view_home_model_news_post.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:foodapp_master/utilities/size_config.dart';


class AllNewsScreen extends StatelessWidget {

  static String id = "all_news_screen";

  @override
  Widget build(BuildContext context) {
    List<CircViewHomeModelNewsPost> listOfAllNews = ModalRoute.of(context).settings.arguments;

    SizeConfig().init(context);
    return Scaffold(
      appBar: AppBar(
        title: Container(
            margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
            child: Image.asset("assets/icons/logo.png", height: 30,)),
      ),
      body: Container(
        margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
        child: ListView.builder(
          itemCount: listOfAllNews.length,
            itemBuilder: (context,itemPosition){
            return NewsCard(latestPost: listOfAllNews[itemPosition],);
            }
        ),
      ),
    );
  }
}
