import 'package:flutter/material.dart';
import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:cricview/utilities/size_config.dart';


class AllNewsScreen extends StatelessWidget {

  static String id = "all_news_screen";

  @override
  Widget build(BuildContext context) {
    List<CircViewHomeModelNewsPost> listOfAllNews = ModalRoute.of(context).settings.arguments;

    SizeConfig().init(context);
    return Scaffold(
      // appBar: AppBar(
      //   title: Container(
      //       margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
      //       child: Row(
      //         children: [
      //           Image.asset("assets/icons/logo.png", height: 30,),
      //           SizedBox(width: 10.0,),
      //           Text('News'),
      //         ],
      //       )),
      // ),
      appBar: AppBar(
        backgroundColor: Colors.white,elevation: 0.0,
        title: Container(
          margin:
          EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 4),
          child: Row(
            children: [
              Container(
                margin: EdgeInsets.symmetric(
                    vertical: SizeConfig.blockSizeVertical * 4),
                child: Image.asset(
                  "assets/images/logo.png",
                  height: 33,
                  width: 90,
                ),
              ),
              SizedBox(
                width: 10.0,
              ),
              Text(
                'News',
                style: TextStyle(color: Colors.black),
              ),
            ],
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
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
