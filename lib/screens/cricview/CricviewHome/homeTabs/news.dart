import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_news_screen.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class News extends StatefulWidget {
  final ScrollController controller;

  News({@required this.controller});

  @override
  _NewsState createState() => _NewsState();
}

class _NewsState extends State<News> {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "home_screen_news_tab");
    super.initState();
    // print('controller ${widget.controller.position.pixels.toString()}');
  }

  @override
  Widget build(BuildContext context) {
    // FirebaseAnalytics().logEvent(name: 'Home_Screen_News_tab',parameters:null);
    // widget.controller.jumpTo(0.1);

    SizeConfig().init(context);

    final cricViewHomeProvider =
        Provider.of<CricviewHomeProvider>(context, listen: false);

    return SingleChildScrollView(
      controller: widget.controller,
      child: Column(
        children: [
          Container(
            margin: EdgeInsets.symmetric(
                horizontal: SizeConfig.blockSizeVertical * 2),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: SizeConfig.blockSizeVertical,
                ),
                Text(
                  "All Trending Blogs",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: SizeConfig.blockSizeVertical * 3),
                ),
                Text(
                  "Get all your news and blog updates here",
                  style: TextStyle(
                      // color: Colors.black,
                      fontSize: SizeConfig.blockSizeVertical * 2),
                ),
                ...cricViewHomeProvider.getListOfAllNews.getRange(0, 16).map<Widget>((post) {
                  return NewsCard(latestPost: post);
                }),
                FlatButton(
                  onPressed: () {
                    Navigator.pushNamed(context, AllNewsScreen.id,
                        arguments: cricViewHomeProvider.getListOfAllNews);
                  },
                  child: Row(
                    children: [
                      Text(
                        "View More",
                        style: TextStyle(color: Theme.of(context).primaryColor),
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Icon(Icons.arrow_forward,
                          color: Theme.of(context).primaryColor)
                    ],
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}
