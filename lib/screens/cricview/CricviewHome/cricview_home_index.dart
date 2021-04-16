import 'dart:io';
import 'package:cricview/screens/select_role_screen/select_role_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cricview/providers/theme_color_provider.dart';
import 'package:cricview/screens/select_role_screen/select_role_functions.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/screens/cricview/CricviewHome/api_handler.dart';
import 'package:cricview/models/cric_view_home_model.dart';
import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:cricview/screens/cricview/CricviewHome/all_news_screen.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
import 'package:cricview/screens/cricview/TalentHunt/talent_hunt_index.dart';
import 'package:cricview/coming_soon.dart';
import 'package:cricview/utilities/shared_pref/shared_pref_util.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:cricview/screens/login_screen.dart';
import 'package:cricview/models/liveScore.dart';
import 'package:cricview/providers/liveScoreProvider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:cricview/providers/customer_data_provider.dart';
import 'package:cricview/services/notification_token.dart';
import 'package:cricview/screens/cricview/CricviewHome/live_Games.dart';

class CricViewHomeIndex extends StatefulWidget {
  @override
  _CricViewHomeIndexState createState() => _CricViewHomeIndexState();
}

// const serverUrl = 'wss://sdew5q3hgh.execute-api.ap-south-1.amazonaws.com/dev';
const serverUrl = 'wss://7r6vw07ihj.execute-api.ap-south-1.amazonaws.com/dev';

class _CricViewHomeIndexState extends State<CricViewHomeIndex> {
  bool isLoading = true;
  CricViewHomeModel data;
  int _current = 0;
  LiveScore _liveScore;

    // BetterPlayerController _betterPlayerController;
  VideoPlayerController _controller;
  ChewieController chewieController;
  List<CarouselClass> listOfTopImages = [
    CarouselClass("ad1.png", 'loginScreen'), //SelectRoleScreen.id
    CarouselClass("ad2.png", TalentHuntIndex.id),
    CarouselClass("score_card", ""),
    // CarouselClass("ad3.png", ComingSoon.id),
    // CarouselClass("ad4.png", ComingSoon.id),
    // "score_card", "ad1.png", "ad2.png", "ad3.png","ad4.png"
  ];

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);

    final cricViewHomeProvider =
        Provider.of<CricviewHomeProvider>(context, listen: false);

    final WebSocketChannel channel = WebSocketChannel.connect(Uri.parse(serverUrl));

    final liveS = Provider.of<LiveScoreProvider>(context, listen: false);

    var notificationToken = NotificationToken();
    var customerData = context.watch<CustomerDataProvider>().customerData;
    if (customerData != null) {
      notificationToken.initialize(context, customerData);
    }

    WidgetsBinding.instance.addPostFrameCallback((_){
     channel.stream.listen((event) {
       print('DATA66');
       print(event);
       _liveScore = liveScoreFromJson(event);
       liveS.setLiveScore(_liveScore);
     });
    });

    // Future.delayed(Duration(seconds: 0),()async{
    //   channel.stream.listen((event) {
    //     print('DATA66');print(event);
    //     if(event!=null) {
    //       _liveScore = liveScoreFromJson(event);
    //       liveS.setLiveScore(_liveScore);
    //     }
    //   });
    // });

    return isLoading
        ? Container(
            child: Center(
            child: Container(
              child: SizedBox(
                width: SizeConfig.blockSizeHorizontal * 40,
                height: SizeConfig.blockSizeHorizontal * 40,
                child: LiquidCircularProgressIndicator(
                  value: 0.40,
                  // Defaults to 0.5.
                  valueColor:
                      AlwaysStoppedAnimation(Color.fromRGBO(212, 14, 81, 1)),
                  // Defaults to the current Theme's accentColor.
                  backgroundColor: Colors.white,
                  // Defaults to the current Theme's backgroundColor.
                  borderColor: Color.fromRGBO(212, 14, 81, 1),
                  borderWidth: 5.0,
                  direction: Axis.vertical,
                  // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        "assets/icons/ng_logo.png",
                        width: SizeConfig.blockSizeHorizontal * 25,
                      ),
                      Text(
                        "Loading...",
                        style: TextStyle(
                          fontSize: SizeConfig.blockSizeVertical * 3,
                          color: Colors.grey[400],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ))
        : SingleChildScrollView(
            child: Container(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: <Widget>[
                      CarouselSlider(
                        options: CarouselOptions(
                            height: SizeConfig.blockSizeVertical * 30,
                            aspectRatio: 16 / 9,
                            viewportFraction: 1,
                            initialPage: 0,
                            autoPlay: true,
                            autoPlayInterval: Duration(seconds: 5),
                            autoPlayAnimationDuration: Duration(seconds: 1),
                            autoPlayCurve: Curves.fastOutSlowIn,
                            enlargeCenterPage: true,
                            onPageChanged: (index, reason) {
                              setState(() {
                                _current = index;
                              });
                            }),
                        items: listOfTopImages.map<Widget>((CarouselClass i) {
                          if (i.imgName == "score_card") {
                            return liveS.liveScore!=null
                                ?  GestureDetector(
                                  onTap: ()=>Navigator.push(context,
                                      MaterialPageRoute(builder: (context) => LiveGames(true))),
                                  child: Container(
                              height: SizeConfig.blockSizeVertical * 22,
                              decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(12),
                                        topLeft: Radius.circular(12))),
                              child: Card(
                                  elevation: 10.0,
                                  child: Column(
                                    mainAxisAlignment:
                                    MainAxisAlignment.center,
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      (liveS.liveScore.stats.data
                                          .manOfTheMatch==null && (liveS.liveScore.stats.data
                                          .bowling==null || liveS.liveScore.stats.data
                                          .bowling.isEmpty))?Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Icon(Icons.circle,color: Colors.black,size: 10,),
                                          SizedBox(width: 5.0,),
                                          Text('Match Starting Soon',style: TextStyle(color: Colors.black),),
                                        ],
                                      ):(liveS.liveScore.stats.data
                                          .manOfTheMatch==null)?
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Icon(Icons.circle,color: Colors.red,size: 10,),
                                          SizedBox(width: 5.0,),
                                          Text('Live',style: TextStyle(color: Colors.red),),
                                        ],
                                      ):Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.center,
                                        crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                        children: [
                                          Icon(Icons.circle,color: Colors.grey,size: 10,),
                                          SizedBox(width: 5.0,),
                                          Text('Match date: ${liveS.liveScore.matchDate.toString()}',style: TextStyle(fontSize: 15),),
                                        ],
                                      ),
                                      // if( liveS.liveScore.stats.data
                                      //     .manOfTheMatch!=null)Row(
                                      //   mainAxisAlignment:
                                      //   MainAxisAlignment.center,
                                      //   crossAxisAlignment:
                                      //   CrossAxisAlignment.center,
                                      //   children: [
                                      //     Icon(Icons.circle,color: Colors.grey,size: 10,),
                                      //     SizedBox(width: 5.0,),
                                      //     Text('Match date: ${liveS.liveScore.matchDate.toString()}',style: TextStyle(fontSize: 15),),
                                      //   ],
                                      // ),
                                      Center(
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              child: Column(
                                                crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                                mainAxisAlignment:
                                                MainAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    width:SizeConfig
                                                        .blockSizeHorizontal*38,
                                                    height: SizeConfig
                                                        .blockSizeHorizontal*6,
                                                    child: Text(
                                                      liveS.liveScore.score.team1,maxLines: 2,
                                                      style: TextStyle(
                                                          color: Colors.black),
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: SizeConfig
                                                        .blockSizeVertical *
                                                        1,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                    CrossAxisAlignment
                                                        .center,
                                                    children: [
                                                      CircleAvatar(
                                                        backgroundColor: Colors.grey,
                                                        radius: 40,
                                                        child: Container(
                                                          decoration: BoxDecoration(
                                                            color:Colors.white,
                                                            shape: BoxShape.circle,
                                                          ),
                                                          child: ClipOval(
                                                            child: CachedNetworkImage(
                                                              height: 78,
                                                              width: 78,
                                                              imageUrl: liveS.liveScore.team1Image,
                                                              fit: BoxFit.cover,
                                                              placeholder: (context, url) =>
                                                                  Center(child: CircularProgressIndicator()),
                                                              errorWidget:
                                                                  (context, url, error) =>
                                                                  Icon(Icons.error),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      // SizedBox(
                                                      //   width: SizeConfig
                                                      //           .blockSizeHorizontal *
                                                      //       1.5,
                                                      // ),
                                                      SizedBox(
                                                        width: 5,
                                                      ),
                                                      Column(
                                                          children: [
                                                            (liveS.score1!=null)?Text(
                                                              liveS.score1,
                                                              style: TextStyle(
                                                                  color:
                                                                  Colors.black,
                                                                  fontSize: SizeConfig
                                                                      .blockSizeVertical *
                                                                      2.7),
                                                            ):Text('Waiting'),
                                                            // Text(
                                                            //   "(34.1)",
                                                            //   style: TextStyle(
                                                            //       // fontSize: SizeConfig.blockSizeVertical * 2.7
                                                            //       ),
                                                            // )
                                                          ])
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(
                                              width : SizeConfig
                                                  .blockSizeVertical *
                                                  2,
                                            ),
                                            Container(
                                              width: 1,
                                              height:
                                              SizeConfig.blockSizeVertical *
                                                  13,
                                              color: Colors.grey,
                                            ),
                                            SizedBox(
                                              width : SizeConfig
                                                  .blockSizeVertical *
                                                  2,
                                            ),
                                            Column(
                                              crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                              mainAxisAlignment:
                                              MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  width:SizeConfig
                                                      .blockSizeHorizontal*38,
                                                  height: SizeConfig
                                                      .blockSizeHorizontal*6,
                                                  child: Text(
                                                    liveS.liveScore.score.team2,
                                                    style: TextStyle(
                                                        color: Colors.black),
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: SizeConfig
                                                      .blockSizeVertical *
                                                      1,
                                                ),
                                                Row(
                                                  crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                                  children: [
                                                    Column(children: [
                                                      ( liveS.score2!=null)?Text(
                                                       liveS.score2,
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontSize: SizeConfig
                                                                .blockSizeVertical *
                                                                2.7),
                                                      ):Text('Waiting'),
                                                      // Text(
                                                      //   "(34.1)",
                                                      //   style: TextStyle(
                                                      //       // fontSize: SizeConfig.blockSizeVertical * 2.7
                                                      //       ),
                                                      // )
                                                    ]),
                                                    SizedBox(
                                                      width:5,
                                                    ),
                                                    CircleAvatar(
                                                      backgroundColor: Colors.grey,
                                                      radius: 40,
                                                      child: Container(
                                                        decoration: BoxDecoration(
                                                          color:Colors.white,
                                                          shape: BoxShape.circle,
                                                        ),
                                                        child: ClipOval(
                                                          child: CachedNetworkImage(
                                                            height: 78,
                                                            width: 78,
                                                            imageUrl: liveS.liveScore.team2Image,
                                                            fit: BoxFit.cover,
                                                            placeholder: (context, url) =>
                                                                Center(child: CircularProgressIndicator()),
                                                            errorWidget:
                                                                (context, url, error) =>
                                                                Icon(Icons.error),
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(height: 5.0,),
                                      if(liveS.liveScore.stats.data.winnerTeam != null)
                                        Text.rich(
                                            TextSpan(
                                                children: [
                                                  TextSpan(text:
                                                  liveS.liveScore.stats.data.winnerTeam
                                                      .toString(),
                                                      style: TextStyle(
                                                          color: Color(0xfffb0055))),
                                                  TextSpan(text:
                                                  ' won by '+liveS.diff.toString()+' runs.',
                                                      style: TextStyle(color: Colors.black)),
                                                ]
                                            ),
                                        ),
                                      if(liveS.liveScore.stats.data.winnerTeam == null
                                      &&  liveS.liveScore.stats.data
                                              .tossWinnerTeam!=null)
                                        Text.rich(
                                          TextSpan(
                                              children: [
                                                TextSpan(text:
                                                liveS.liveScore.stats.data
                                                    .tossWinnerTeam
                                                    .toString(),
                                                    style: TextStyle(
                                                        color: Color(0xfffb0055))),
                                                TextSpan(text:
                                                ' won the toss.',
                                                    style: TextStyle(
                                                        color: Colors.black)),
                                              ]
                                          ),
                                        ),
                                    ],
                                  ),
                              ),
                            ),
                                )
                                      // ? Container(
                                      //     color: Colors.white,
                                      //     height:
                                      //         SizeConfig.blockSizeVertical * 28,
                                      //     child: Center(
                                      //       child: Column(
                                      //         mainAxisAlignment:
                                      //             MainAxisAlignment.center,
                                      //         children: [
                                      //           Container(
                                      //             height: SizeConfig
                                      //                     .blockSizeVertical *
                                      //                 20,
                                      //             decoration: BoxDecoration(
                                      //                 color: Colors.white,
                                      //                 borderRadius:
                                      //                     BorderRadius.only(
                                      //                         topRight: Radius
                                      //                             .circular(12),
                                      //                         topLeft: Radius
                                      //                             .circular(
                                      //                                 12))),
                                      //             child: Center(
                                      //               child: Row(
                                      //                 mainAxisAlignment:
                                      //                     MainAxisAlignment
                                      //                         .spaceEvenly,
                                      //                 crossAxisAlignment:
                                      //                     CrossAxisAlignment
                                      //                         .center,
                                      //                 children: [
                                      //                   Container(
                                      //                     child: Column(
                                      //                       mainAxisAlignment:
                                      //                           MainAxisAlignment
                                      //                               .center,
                                      //                       children: [
                                      //                         Text(
                                      //                           "India",
                                      //                           style: TextStyle(
                                      //                               color: Colors
                                      //                                   .black),
                                      //                         ),
                                      //                         SizedBox(
                                      //                           height: SizeConfig
                                      //                                   .blockSizeVertical *
                                      //                               1,
                                      //                         ),
                                      //                         Row(
                                      //                           crossAxisAlignment:
                                      //                               CrossAxisAlignment
                                      //                                   .center,
                                      //                           children: [
                                      //                             CircleAvatar(
                                      //                               radius: 45,
                                      //                             ),
                                      //                             SizedBox(
                                      //                               width: SizeConfig
                                      //                                       .blockSizeHorizontal *
                                      //                                   2,
                                      //                             ),
                                      //                             Column(
                                      //                                 children: [
                                      //                                   Text(
                                      //                                     "126/5",
                                      //                                     style: TextStyle(
                                      //                                         color: Colors.black,
                                      //                                         fontSize: SizeConfig.blockSizeVertical * 2.7),
                                      //                                   ),
                                      //                                   Text(
                                      //                                     "(34.1)",
                                      //                                     style: TextStyle(
                                      //                                         // fontSize: SizeConfig.blockSizeVertical * 2.7
                                      //                                         ),
                                      //                                   )
                                      //                                 ])
                                      //                           ],
                                      //                         ),
                                      //                       ],
                                      //                     ),
                                      //                   ),
                                      //                   Container(
                                      //                     width: 1,
                                      //                     height: SizeConfig
                                      //                             .blockSizeVertical *
                                      //                         10,
                                      //                     color: Colors.grey,
                                      //                   ),
                                      //                   Column(
                                      //                     mainAxisAlignment:
                                      //                         MainAxisAlignment
                                      //                             .center,
                                      //                     children: [
                                      //                       Text(
                                      //                         "Australia",
                                      //                         style: TextStyle(
                                      //                             color: Colors
                                      //                                 .black),
                                      //                       ),
                                      //                       SizedBox(
                                      //                         height: SizeConfig
                                      //                                 .blockSizeVertical *
                                      //                             1,
                                      //                       ),
                                      //                       Row(
                                      //                         crossAxisAlignment:
                                      //                             CrossAxisAlignment
                                      //                                 .center,
                                      //                         children: [
                                      //                           Column(
                                      //                               children: [
                                      //                                 Text(
                                      //                                   "126/5",
                                      //                                   style: TextStyle(
                                      //                                       color:
                                      //                                           Colors.black,
                                      //                                       fontSize: SizeConfig.blockSizeVertical * 2.7),
                                      //                                 ),
                                      //                                 Text(
                                      //                                   "(34.1)",
                                      //                                   style: TextStyle(
                                      //                                       // fontSize: SizeConfig.blockSizeVertical * 2.7
                                      //                                       ),
                                      //                                 )
                                      //                               ]),
                                      //                           SizedBox(
                                      //                             width: SizeConfig
                                      //                                     .blockSizeHorizontal *
                                      //                                 2,
                                      //                           ),
                                      //                           CircleAvatar(
                                      //                             radius: 45,
                                      //                           ),
                                      //                         ],
                                      //                       ),
                                      //                     ],
                                      //                   ),
                                      //                 ],
                                      //               ),
                                      //             ),
                                      //           ),
                                      //           Container(
                                      //             // margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                                      //             padding: EdgeInsets.symmetric(
                                      //                 horizontal: SizeConfig
                                      //                         .blockSizeHorizontal *
                                      //                     5),
                                      //             height: SizeConfig
                                      //                     .blockSizeVertical *
                                      //                 5,
                                      //             decoration: BoxDecoration(
                                      //                 color: Colors.grey[200],
                                      //                 borderRadius:
                                      //                     BorderRadius.only(
                                      //                         bottomRight:
                                      //                             Radius
                                      //                                 .circular(
                                      //                                     12),
                                      //                         bottomLeft: Radius
                                      //                             .circular(
                                      //                                 12))),
                                      //             child: Row(
                                      //               mainAxisAlignment:
                                      //                   MainAxisAlignment
                                      //                       .spaceEvenly,
                                      //               children: [
                                      //                 CircleAvatar(
                                      //                   radius: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       2,
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //                 Container(
                                      //                   height: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   width: SizeConfig
                                      //                           .blockSizeVertical *
                                      //                       4,
                                      //                   decoration:
                                      //                       BoxDecoration(
                                      //                     // borderRadius: BorderRadius.circular(50),
                                      //                     shape:
                                      //                         BoxShape.circle,
                                      //                     border: Border.all(
                                      //                         color:
                                      //                             Colors.pink,
                                      //                         width: 3),
                                      //                   ),
                                      //                   child: Center(
                                      //                     child: Text("1"),
                                      //                   ),
                                      //                 ),
                                      //               ],
                                      //             ),
                                      //           )
                                      //         ],
                                      //       ),
                                      //     ),
                                      //   )
                                      : Container(
                                          child: Center(
                                            child: Text('Loading!'),
                                          ),
                                        );
                          }
                          return GestureDetector(
                            onTap: () {
                              if (i.routeName == 'loginScreen') {
                                int userType =
                                    PreferenceUtils.getInt("userTypeForRole");
                                print(userType == userTypeSeller);
                                if (userType != userTypeBuyer &&
                                    userType != userTypeSeller) {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              LoginScreen(role: 'Buyer')));
                                  // Navigator.pushNamed(context, SelectRoleScreen.id);
                                } else {
                                  if (userType == userTypeBuyer) {
                                    context
                                        .read<ThemeColorProvider>()
                                        .changeThemeColor('customer');
                                    customerPage(context);
                                  } else {
                                    context
                                        .read<ThemeColorProvider>()
                                        .changeThemeColor('chef');
                                    chefPage(context);
                                  }
                                }
                                // Navigator.push(context,
                                //     MaterialPageRoute(builder: (context) => LoginScreen(role: 'Buyer')));
                              } else
                                Navigator.pushNamed(context, i.routeName);
                            },
                            child: Container(
                              color: Colors.black,
                              width: SizeConfig.blockSizeHorizontal * 100,
                              height: SizeConfig.blockSizeVertical * 30,
                              child: Image.asset(
                                "assets/images/${i.imgName}",
                                fit: BoxFit.fill,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: listOfTopImages.map((i) {
                          int index = listOfTopImages.indexOf(i);
                          return Container(
                            width: 8.0,
                            height: 8.0,
                            margin: EdgeInsets.symmetric(
                                vertical: 10.0, horizontal: 2.0),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _current == index
                                  ? Colors.black87
                                  : Colors.black26,
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  SizedBox(
                    height: SizeConfig.blockSizeVertical * 2,
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(
                        horizontal: SizeConfig.blockSizeVertical * 2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "NEWS",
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
                        ...cricViewHomeProvider.getListOfLatestNews
                            .map<Widget>((post) {
                          return NewsCard(latestPost: post);
                        }),
                        FlatButton(
                          onPressed: () {
                            Navigator.pushNamed(context, AllNewsScreen.id,
                                arguments:
                                    cricViewHomeProvider.getListOfAllNews);
                          },
                          child: Row(
                            children: [
                              Text(
                                "View More",
                                style: TextStyle(
                                    color: Theme.of(context).primaryColor),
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
                          height: 200,
                          child: ListView(
                            scrollDirection: Axis.horizontal,
                            children:
                                cricViewHomeProvider.getListOfVideos.map((i) {
                              return Builder(
                                builder: (BuildContext context) {
                                  print(528);
                                  print(i.urlToImage);
                                  return GestureDetector(
                                    onTap: () {
                                      launch(i.url);
                                    },
                                    child: Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: Container(
                                            width:
                                                SizeConfig.blockSizeHorizontal *
                                                    40,
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    20,
                                            margin: EdgeInsets.symmetric(
                                                horizontal: SizeConfig
                                                        .blockSizeHorizontal *
                                                    2),
                                            decoration: BoxDecoration(
                                                color: Colors.black,
                                                gradient: LinearGradient(
                                                  colors: [
                                                    Color.fromRGBO(
                                                        62, 46, 213, 1),
                                                    Color.fromRGBO(
                                                        212, 14, 81, 1),
                                                  ],
                                                  begin: FractionalOffset(
                                                      0.0, 0.0),
                                                  end: FractionalOffset(
                                                      0.0, 1.0),
                                                  stops: [0.0, 1.0],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(6)),
                                            child: Stack(
                                              children: [
                                                Image.network(
                                                  "${i.urlToImage}",
                                                  fit: BoxFit.fill,
                                                  width: SizeConfig
                                                          .blockSizeHorizontal *
                                                      40,
                                                  height: SizeConfig
                                                          .blockSizeVertical *
                                                      20,
                                                ),
                                                Center(
                                                  child: Image.asset(
                                                    "assets/icons/instagram.png",
                                                    width: SizeConfig
                                                            .blockSizeHorizontal *
                                                        10,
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

                        BannerWidget(
                          assetName: "ad1.png",
                          onTap: () {
                            // int userType = PreferenceUtils.getInt("userTypeForRole");
                            // if(userType != userTypeBuyer && userType != userTypeSeller){
                            //   Navigator.pushNamed(context, SelectRoleScreen.id);
                            // }else{
                            //   if(userType == userTypeBuyer){
                            //     context.read<ThemeColorProvider>().changeThemeColor('customer');
                            //     customerPage(context);
                            //   }else{
                            //     context
                            //         .read<ThemeColorProvider>()
                            //         .changeThemeColor('chef');
                            //     chefPage(context);
                            //   }
                            // }
                            int userType =
                                PreferenceUtils.getInt("userTypeForRole");
                            print(userType == userTypeSeller);
                            if (userType != userTypeBuyer &&
                                userType != userTypeSeller) {
                              Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          LoginScreen(role: 'Buyer')));
                              // Navigator.pushNamed(context, SelectRoleScreen.id);
                            } else {
                              if (userType == userTypeBuyer) {
                                context
                                    .read<ThemeColorProvider>()
                                    .changeThemeColor('customer');
                                customerPage(context);
                              } else {
                                context
                                    .read<ThemeColorProvider>()
                                    .changeThemeColor('chef');
                                chefPage(context);
                              }
                            }
                          },
                        ),

                        BannerWidget(
                          assetName: "ad2.png",
                          onTap: () {
                            Navigator.push(context, MaterialPageRoute(
                                builder: (BuildContext context) {
                              return TalentHuntIndex();
                            }));
                          },
                        ),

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
                  )
                ],
              ),
            ),
          );
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() {
    // Enable hybrid composition.

    if (Platform.isAndroid) WebView.platform = SurfaceAndroidWebView();

    List<CircViewHomeModelNewsPost> listOfLatestNews = [];
    List<CircViewHomeModelNewsPost> listOfAllNews = [];
    List<LatestVideos> listOfVideos = [];

    Future.delayed(Duration.zero, () async {
      final cricViewHomeProvider =
          Provider.of<CricviewHomeProvider>(context, listen: false);
      if (cricViewHomeProvider.getListOfAllNews.isEmpty) {
        var response =
            await CricViewHomeApiHandler.getLListOfAllNewsAndVideos();
        print(response);
        if (response != null) {
          response["data"][2]["latestCricview"].forEach((e) {
            listOfLatestNews.add(CircViewHomeModelNewsPost.fromJson(e));
            cricViewHomeProvider.setListOfLatestNews(listOfLatestNews);
          });
          response["data"][2]["cricviewCrawler"].forEach((e) {
            listOfAllNews.add(CircViewHomeModelNewsPost.fromJson(e));
            cricViewHomeProvider.setListOfAllNews(listOfAllNews);
          });
          data = CricViewHomeModel.fromJson(response);
          listOfVideos = data.data.first.latestVideos;
          cricViewHomeProvider.setListOfVideos(listOfVideos);
          if (this.mounted)
            setState(() {
              isLoading = false;
            });
        }
      } else {
        setState(() {
          isLoading = false;
        });
      }
    });
  }
}

class BannerWidget extends StatelessWidget {
  final String assetName;
  final Function onTap;

  BannerWidget({this.assetName, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
          margin: EdgeInsets.symmetric(
              horizontal: SizeConfig.blockSizeHorizontal * 5,
              vertical: SizeConfig.blockSizeVertical * 1),
          height: SizeConfig.blockSizeVertical * 20,
          width: SizeConfig.screenWidth,
          color: Colors.white,
          child: Image.asset("assets/images/$assetName", fit: BoxFit.cover)),
    );
  }
}

class CarouselClass {
  String routeName;
  String imgName;

  CarouselClass(this.imgName, this.routeName);
}
