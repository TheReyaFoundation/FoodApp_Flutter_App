import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/youtube_video_screen.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_interviews_screen.dart';

class Interview extends StatefulWidget {
  final ScrollController controller;

  Interview({@required this.controller});

  @override
  _InterviewState createState() => _InterviewState();
}

class _InterviewState extends State<Interview> {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "home_screen_interview_tab");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // widget.controller.jumpTo(0.1);
    SizeConfig().init(context);

    final cricViewHomeProvider =
        Provider.of<CricviewHomeProvider>(context, listen: false);

    return SingleChildScrollView(
      controller: widget.controller,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                vertical: SizeConfig.blockSizeVertical * 2),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Popular Interviews",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Watch popular interviews of your favorites",
                    style: TextStyle(
                        // color: Colors.grey,
                        fontSize: SizeConfig.blockSizeVertical * 2),
                  ),
                ),
                SizedBox(
                  height: 8.0,
                ),
                Container(
                  height: 150,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: cricViewHomeProvider.getYoutubePopularVideos
                        .getRange(0, 16)
                        .map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          // print(528);
                          // print(i.urlToImage);
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => YouTubeVideoScreen(
                                    key: Key("YouTubeVideo" + i.id),
                                    youtubeVideos: i,
                                  ),
                                ),
                              );
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: SizeConfig.blockSizeHorizontal * 40,
                                  height: SizeConfig.blockSizeVertical * 20,
                                  margin: EdgeInsets.symmetric(
                                      horizontal:
                                          SizeConfig.blockSizeHorizontal * 2),
                                  decoration: BoxDecoration(
                                      color: Colors.black,
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.fromRGBO(62, 46, 213, 1),
                                          Color.fromRGBO(212, 14, 81, 1),
                                        ],
                                        begin: FractionalOffset(0.0, 0.0),
                                        end: FractionalOffset(0.0, 1.0),
                                        stops: [0.0, 1.0],
                                      ),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          "${i.thumbnails}",
                                          fit: BoxFit.fill,
                                          width:
                                              SizeConfig.blockSizeHorizontal *
                                                  40,
                                          height:
                                              SizeConfig.blockSizeVertical * 20,
                                        ),
                                      ),
                                      Center(
                                        child: Icon(
                                          Icons.play_circle_outline,
                                          size: 30,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Text(
                                          i.title,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: FlatButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => AllInterviewScreen(
                                title: "Popular Interviews")),
                      );
                    },
                    child: Row(
                      children: [
                        Text(
                          "View More",
                          style:
                              TextStyle(color: Theme.of(context).primaryColor),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Icon(Icons.arrow_forward,
                            color: Theme.of(context).primaryColor)
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(
                vertical: SizeConfig.blockSizeVertical * 2),
            color: Colors.grey[200],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "All Interviews",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Watch all interviews of your favorites",
                    style: TextStyle(
                        // color: Colors.grey,
                        fontSize: SizeConfig.blockSizeVertical * 2),
                  ),
                ),
                SizedBox(
                  height: 8.0,
                ),
                Container(
                  height: 150,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: cricViewHomeProvider.getYoutubeVideosList
                        .getRange(0, 16)
                        .map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          // print(528);
                          // print(i.urlToImage);
                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => YouTubeVideoScreen(
                                    key: Key("Videos" + i.id),
                                    youtubeVideos: i,
                                  ),
                                ),
                              );
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder: (context) => VideoItems(
                              //       videoUrl: i.mediaUrl,
                              //       caption: i.caption,
                              //       igUrl: i.permalink,
                              //       looping: true,
                              //       key: Key(i.thumbnailUrl),
                              //       autoplay: true,
                              //     ),
                              //   ),
                              // );
                            },
                            child: Stack(
                              children: [
                                Container(
                                  width: SizeConfig.blockSizeHorizontal * 40,
                                  height: SizeConfig.blockSizeVertical * 20,
                                  margin: EdgeInsets.symmetric(
                                      horizontal:
                                          SizeConfig.blockSizeHorizontal * 2),
                                  decoration: BoxDecoration(
                                      color: Colors.black,
                                      gradient: LinearGradient(
                                        colors: [
                                          Color.fromRGBO(62, 46, 213, 1),
                                          Color.fromRGBO(212, 14, 81, 1),
                                        ],
                                        begin: FractionalOffset(0.0, 0.0),
                                        end: FractionalOffset(0.0, 1.0),
                                        stops: [0.0, 1.0],
                                      ),
                                      borderRadius: BorderRadius.circular(10)),
                                  child: Stack(
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          "${i.thumbnails}",
                                          fit: BoxFit.fill,
                                          width:
                                              SizeConfig.blockSizeHorizontal *
                                                  40,
                                          height:
                                              SizeConfig.blockSizeVertical * 20,
                                        ),
                                      ),
                                      Center(
                                        // child: Image.asset(
                                        //   "assets/icons/instagram.png",
                                        //   width:
                                        //   SizeConfig.blockSizeHorizontal *
                                        //       10,
                                        // ),
                                        child: Icon(
                                          Icons.play_circle_outline,
                                          size: 30,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Text(
                                          i.title,
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: FlatButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AllInterviewScreen(
                            title: "All Interviews",
                          ),
                        ),
                      );
                    },
                    child: Row(
                      children: [
                        Text(
                          "View More",
                          style:
                              TextStyle(color: Theme.of(context).primaryColor),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Icon(Icons.arrow_forward,
                            color: Theme.of(context).primaryColor)
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
