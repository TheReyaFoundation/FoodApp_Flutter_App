import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
// import 'package:cricview/providers/theme_color_provider.dart';
// import 'package:cricview/screens/select_role_screen/select_role_functions.dart';
// import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
// import 'package:cricview/utilities/constants.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_news_screen.dart';
// import 'package:url_launcher/url_launcher.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
// import 'package:cricview/screens/cricview/TalentHunt/talent_hunt_index.dart';
// import 'package:cricview/screens/login_screen.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:cricview/components/video_items.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_video_screen.dart';
import 'package:cricview/screens/cricview/CricviewHome/video_arguments_class.dart';

class AllNews extends StatefulWidget {
  final ScrollController controller;

  AllNews({@required this.controller});

  @override
  _AllNewsState createState() => _AllNewsState();
}

class _AllNewsState extends State<AllNews> {
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "home_screen_allNews_tab");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    // widget.controller.jumpTo(0.1);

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
                  "All News",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: SizeConfig.blockSizeVertical * 3),
                ),
                Text(
                  "Get all your updates here",
                  style: TextStyle(
                      // color: Colors.black,
                      fontSize: SizeConfig.blockSizeVertical * 2),
                ),
                ...cricViewHomeProvider.getListOfAllNews
                    .getRange(0, 3)
                    .map<Widget>((post) {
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
                    "Featured Videos",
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
                Container(
                  height: 150,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: cricViewHomeProvider.getListOfVideos
                        .getRange(0, 8)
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
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(6),
                                  child: Container(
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
                                        borderRadius: BorderRadius.circular(6)),
                                    child: Stack(
                                      children: [
                                        Image.network(
                                          "${i.thumbnailUrl}",
                                          fit: BoxFit.fill,
                                          width:
                                              SizeConfig.blockSizeHorizontal *
                                                  40,
                                          height:
                                              SizeConfig.blockSizeVertical * 20,
                                        ),
                                        Center(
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
                                            maxLines: 2,
                                            style:
                                                TextStyle(color: Colors.white),
                                          ),
                                        )
                                      ],
                                    ),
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
                )
              ],
            ),
          ),
          // Container(
          //   margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 2,),
          //   child: CarouselSlider(
          //     options: CarouselOptions(
          //       height: 200.0,
          //       aspectRatio: 16/9,
          //       viewportFraction: 0.80,
          //       initialPage: 0,
          //       autoPlay: true,
          //       autoPlayInterval: Duration(seconds: 5),
          //       autoPlayAnimationDuration: Duration(seconds: 1),
          //       autoPlayCurve: Curves.fastOutSlowIn,
          //       enlargeCenterPage: true,
          //     ),
          //     items: cricViewHomeProvider.getListOfVideos.map((i) {
          //       return Builder(
          //         builder: (BuildContext context) {
          //           return GestureDetector(
          //             onTap: (){
          //               launch(i.url);
          //             },
          //             child: Stack(
          //               children: [
          //                 ClipRRect(
          //                   borderRadius: BorderRadius.circular(12),
          //                   child: Container(
          //                     width: SizeConfig.blockSizeHorizontal * 100,
          //                     height: SizeConfig.blockSizeVertical * 30,
          //                     decoration: BoxDecoration(
          //                         color: Colors.black,
          //                         gradient: LinearGradient(
          //                           colors: [
          //                             Color.fromRGBO(62, 46, 213,1),
          //                             Color.fromRGBO(212, 14, 81,1),
          //                           ],
          //                           begin: FractionalOffset(0.0, 0.0),
          //                           end:  FractionalOffset(0.0, 1.0),
          //                           stops: [0.0, 1.0],
          //                         ),
          //                         borderRadius: BorderRadius.circular(12)
          //                     ),
          //                     child: Image.network("${i.urlToImage}",),
          //                   ),
          //                 ),
          //                 Center(
          //                   child: Image.asset("assets/icons/youtube.png",
          //                     width: SizeConfig.blockSizeHorizontal *15,),
          //                 )
          //               ],
          //             ),
          //           );
          //         },
          //       );
          //     }).toList(),
          //   ),
          // ),

          //banner Widgets
          // BannerWidget(
          //   assetName: "ad1.png",
          //   onTap: () {
          //     // int userType = PreferenceUtils.getInt("userTypeForRole");
          //     // if(userType != userTypeBuyer && userType != userTypeSeller){
          //     //   Navigator.pushNamed(context, SelectRoleScreen.id);
          //     // }else{
          //     //   if(userType == userTypeBuyer){
          //     //     context.read<ThemeColorProvider>().changeThemeColor('customer');
          //     //     customerPage(context);
          //     //   }else{
          //     //     context
          //     //         .read<ThemeColorProvider>()
          //     //         .changeThemeColor('chef');
          //     //     chefPage(context);
          //     //   }
          //     // }
          //     int userType = PreferenceUtils.getInt("userTypeForRole");
          //     print(userType == userTypeSeller);
          //     if (userType != userTypeBuyer &&
          //         userType != userTypeSeller) {
          //       Navigator.push(
          //           context,
          //           MaterialPageRoute(
          //               builder: (context) =>
          //                   LoginScreen(role: 'Buyer')));
          //       // Navigator.pushNamed(context, SelectRoleScreen.id);
          //     } else {
          //       if (userType == userTypeBuyer) {
          //         context
          //             .read<ThemeColorProvider>()
          //             .changeThemeColor('customer');
          //         customerPage(context);
          //       } else {
          //         context
          //             .read<ThemeColorProvider>()
          //             .changeThemeColor('chef');
          //         chefPage(context);
          //       }
          //     }
          //   },
          // ),
          //
          // BannerWidget(
          //   assetName: "ad2.png",
          //   onTap: () {
          //     Navigator.push(context,
          //         MaterialPageRoute(builder: (BuildContext context) {
          //           return TalentHuntIndex();
          //         }));
          //   },
          // ),

          // BannerWidget(
          //   assetName: "ad3.png",
          //   onTap: (){
          //     Navigator.pushNamed(context, ComingSoon.id);
          //   },
          // ),
          //
          // BannerWidget(
          //   assetName: "ad4.png",
          //   onTap: (){
          //     Navigator.pushNamed(context, ComingSoon.id);
          //   },
          // ),
        ],
      ),
    );
  }
}

// class BannerWidget extends StatelessWidget {
//   final String assetName;
//   final Function onTap;
//
//   BannerWidget({this.assetName, this.onTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//           margin: EdgeInsets.symmetric(
//               horizontal: SizeConfig.blockSizeHorizontal * 5,
//               vertical: SizeConfig.blockSizeVertical * 1),
//           height: SizeConfig.blockSizeVertical * 20,
//           width: SizeConfig.screenWidth,
//           color: Colors.white,
//           child: Image.asset("assets/images/$assetName", fit: BoxFit.cover)),
//     );
//   }
// }

class CarouselClass {
  String routeName;
  String imgName;

  CarouselClass(this.imgName, this.routeName);
}
