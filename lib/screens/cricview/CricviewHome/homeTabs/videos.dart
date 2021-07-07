import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cricview/components/video_items.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_video_screen.dart';
import 'package:cricview/screens/cricview/CricviewHome/video_arguments_class.dart';

class Videos extends StatefulWidget {
  final ScrollController controller;

  Videos({@required this.controller});

  @override
  _VideosState createState() => _VideosState();
}

class _VideosState extends State<Videos> {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "home_screen_videos_tab");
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
                    "Trending Videos",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Watch all trending Videos of your favorites",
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
                    children: cricViewHomeProvider.getLatestVideos
                        .getRange(0, 16)
                        .map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          // print(528);
                          // print(i.urlToImage);
                          return GestureDetector(
                            onTap: () {
                              // launch(i.url);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoItems(
                                    videoUrl: i.mediaUrl,
                                    caption: i.caption,
                                    igUrl: i.permalink,
                                    looping: true,
                                    key: Key(i.thumbnailUrl),
                                    autoplay: true,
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
                                          "${i.thumbnailUrl}",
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
                                          i.caption,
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
                          // return Container(
                          //   width: SizeConfig.screenWidth/2,
                          //   child: VideoItems(
                          //     videoPlayerController: VideoPlayerController
                          //         .network(
                          //         'https://video.cdninstagram.com/v/t50.2886-16/184703076_392565408519591_4813970124508042314_n.mp4?_nc_cat=104&vs=17867673083436407_235449648&_nc_vs=HBksFQAYJEdHUllBZ3VuMWJsQkNXVUJBRW9VcFo1U3FNNUNia1lMQUFBRhUAAsgBABUAGCRHQy1kLUFwTzU3emoyVlVCQUE1LWdTMy1uaVZVYmtZTEFBQUYVAgLIAQAoABgAGwGIB3VzZV9vaWwBMRUAACbu6u%2FJuKO9PxUCKAJDMywXQE4AAAAAAAAYEmRhc2hfYmFzZWxpbmVfMV92MREAdeoHAA%3D%3D&ccb=1-3&_nc_sid=59939d&efg=eyJ2ZW5jb2RlX3RhZyI6InZ0c192b2RfdXJsZ2VuLjQ4MC5mZWVkIn0%3D&_nc_ohc=7iRu3PaNDHoAX8SNbrj&_nc_ht=video.cdninstagram.com&oh=d314af6079f10b6739b4523fe96e1af0&oe=60D0B63B&_nc_rid=66d041e341'),
                          //     looping: false,
                          //     key: Key(i.url),
                          //     autoplay: false,
                          //   ),
                          // );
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
                      Navigator.pushNamed(context, AllVideoScreen.id,
                          arguments: VideoScreenArguments('Trending Videos',
                              cricViewHomeProvider.getLatestVideos));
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
                    "Top Videos",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Watch all top of your favorites",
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
                    children: cricViewHomeProvider.getTopVideos
                        .getRange(0, 16)
                        .map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          // print(528);
                          // print(i.urlToImage);
                          return GestureDetector(
                            onTap: () {
                              // launch(i.url);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoItems(
                                    videoUrl: i.mediaUrl,
                                    caption: i.caption,
                                    igUrl: i.permalink,
                                    looping: true,
                                    key: Key(i.thumbnailUrl),
                                    autoplay: true,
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
                                          "${i.thumbnailUrl}",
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
                                          i.caption,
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
                      Navigator.pushNamed(context, AllVideoScreen.id,
                          arguments: VideoScreenArguments(
                              'Top Videos', cricViewHomeProvider.getTopVideos));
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
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "All Videos",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3),
                  ),
                ),
                Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: SizeConfig.blockSizeVertical * 2),
                  child: Text(
                    "Watch all of your favorite videos",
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
                    children: cricViewHomeProvider.getListOfVideos
                        .getRange(0, 16)
                        .map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          // print(528);
                          // print(i.urlToImage);
                          return GestureDetector(
                            onTap: () {
                              // launch(i.url);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoItems(
                                    videoUrl: i.mediaUrl,
                                    caption: i.caption,
                                    igUrl: i.permalink,
                                    looping: true,
                                    key: Key(i.thumbnailUrl),
                                    autoplay: true,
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
                                          "${i.thumbnailUrl}",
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
                                          Icons.play_circle_outline_rounded,
                                          size: 30,
                                          color: Colors.white,
                                        ),
                                      ),
                                      Align(
                                        alignment: Alignment.bottomCenter,
                                        child: Text(
                                          i.caption,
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
                      Navigator.pushNamed(context, AllVideoScreen.id,
                          arguments: VideoScreenArguments('All Videos',
                              cricViewHomeProvider.getListOfVideos));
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
