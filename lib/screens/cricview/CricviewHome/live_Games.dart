import 'package:cricview/utilities/size_config.dart';
import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:cricview/models/liveScore.dart';
import 'package:cricview/providers/liveScoreProvider.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

// import 'package:web_socket_channel/status.dart' as status;
// import 'package:cricview/providers/customer_data_provider.dart';
// import 'package:cricview/services/notification_token.dart';

//fe0813
class LiveGames extends StatefulWidget {
  final bool appBar;

  LiveGames(this.appBar);

  @override
  _LiveGamesState createState() => _LiveGamesState();
}

// const serverUrl = 'wss://sdew5q3hgh.execute-api.ap-south-1.amazonaws.com/dev';
// const serverUrl = 'wss://7r6vw07ihj.execute-api.ap-south-1.amazonaws.com/dev' ;
const serverUrl = 'wss://7r6vw07ihj.execute-api.ap-south-1.amazonaws.com/dev';

class _LiveGamesState extends State<LiveGames> {

  final WebSocketChannel channel =
      WebSocketChannel.connect(Uri.parse(serverUrl));

  // var notificationToken = NotificationToken();

  @override
  void dispose() {
    channel.sink.close(); //status.goingAway
    super.dispose();
  }
  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "LiveGame_Screen");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    // FirebaseAnalytics().logEvent(name: 'LiveGame_Screen',parameters:null);

    SizeConfig().init(context);
    final theme = Theme.of(context);
    final liveS = Provider.of<LiveScoreProvider>(context, listen: false);
    // var customerData = context
    //     .watch<CustomerDataProvider>()
    //     .customerData;
    // if (customerData != null) {
    //   notificationToken.initialize(context, customerData);
    // }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.appBar)
              Padding(
                padding: const EdgeInsets.only(top: 25.0, left: 10),
                child: Row(
                  children: [
                    IconButton(
                      color: Colors.black,
                      icon: Icon(Icons.arrow_back_sharp),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: SizeConfig.screenWidth - 80,
                            height: 40,
                            child: Center(
                              child: Text(
                                liveS.liveScore.team1 +
                                    ' VS ' +
                                    liveS.liveScore.team2,
                                maxLines: 3,
                                style: TextStyle(color: Colors.black),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),
            StreamBuilder(
              stream: channel.stream,
              builder: (context, snapshot) {
                print(43);
                print(snapshot.data);
                LiveScore liveScore;
                (snapshot.hasData)
                    ? liveScore = liveScoreFromJson(snapshot.data)
                    : liveScore = null;
                // WidgetsBinding.instance.addPostFrameCallback((_){
                //
                // });

                Future.delayed(Duration(seconds: 0), () async {
                  if (snapshot.hasData) {
                    liveS.setLiveScore(liveScore);
                  }
                });
                return liveS.liveScore != null
                    ? Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          // color: Colors.white,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Card(
                                color: Colors.white,
                                elevation: 2.0,
                                child: Padding(
                                  padding: const EdgeInsets.all(21.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text('Result',
                                          style: TextStyle(
                                              color: Color(0xff505050),
                                              fontSize: 18)),
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          (liveS.liveScore.stats.data
                                                          .manOfTheMatch ==
                                                      null &&
                                                  (liveS.liveScore.stats.data
                                                              .bowling ==
                                                          null ||
                                                      liveS.liveScore.stats.data
                                                          .bowling.isEmpty))
                                              ? Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Icon(
                                                      Icons.circle,
                                                      color: Colors.black,
                                                      size: 10,
                                                    ),
                                                    SizedBox(
                                                      width: 5.0,
                                                    ),
                                                    Text(
                                                      'Match Starting Soon',
                                                      style: TextStyle(
                                                          color: Colors.black),
                                                    ),
                                                  ],
                                                )
                                              : (liveS.liveScore.stats.data
                                                          .manOfTheMatch ==
                                                      null &&
                                                    liveS.liveScore.stats.data.tossWinnerTeam!='no toss')
                                                  ? Row(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: [
                                                        Icon(
                                                          Icons.circle,
                                                          color: Colors.red,
                                                          size: 10,
                                                        ),
                                                        SizedBox(
                                                          width: 5.0,
                                                        ),
                                                        Text(
                                                          'Live',
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.red),
                                                        ),
                                                      ],
                                                    )
                                                  : (liveS.liveScore.stats.data.tossWinnerTeam!='no toss')?
                                          Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .center,
                                            crossAxisAlignment:
                                            CrossAxisAlignment
                                                .center,
                                            children: [
                                              Icon(
                                                Icons.circle,
                                                color:
                                                Colors.grey,
                                                size: 10,
                                              ),
                                              SizedBox(
                                                width: 5.0,
                                              ),
                                              Text(
                                                'Match date: ${liveS.liveScore.matchDate.toString()}',
                                                style: TextStyle(
                                                    fontSize: 14),
                                              ),
                                            ],
                                          ):SizedBox(height: 0.0,width: 0.0,),
                                        ],
                                      ),
                                      Row(
                                        // crossAxisAlignment: CrossAxisAlignment.stretch,
                                        // mainAxisSize: MainAxisSize.min,
                                        // mainAxisAlignment:
                                        //     MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(100.0)),
                                              border: Border.all(
                                                color: Colors.grey.shade500,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            height: 47,
                                            width: 47,
                                            child: Center(
                                              child: ClipOval(
                                                // borderRadius:
                                                // BorderRadius.circular(10),
                                                child: CachedNetworkImage(
                                                  // width: 60,
                                                  imageUrl: liveS
                                                      .liveScore.team1Image,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      CircularProgressIndicator(),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Icon(Icons.error),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 5.0),
                                          SizedBox(
                                            width:
                                                SizeConfig.screenWidth / 1.98,
                                            // height: SizeConfig
                                            //     .blockSizeHorizontal *
                                            //     10,
                                            child: Text(
                                              liveS.liveScore.score.team1,
                                              maxLines: 2,
                                              style: TextStyle(
                                                  color: Color(0xff505050),
                                                  fontSize: 18),
                                            ),
                                          ),
                                          SizedBox(width: 3.0),
                                          (liveS.score1 != null)
                                              ? Text(
                                                  liveS.score1,
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: SizeConfig
                                                              .blockSizeVertical *
                                                          2.7),
                                                )
                                              : Text('Waiting'),
                                        ],
                                      ),
                                      SizedBox(height: 9.0),
                                      Row(
                                        // mainAxisAlignment:
                                        //     MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius: BorderRadius.all(
                                                  Radius.circular(100.0)),
                                              border: Border.all(
                                                color: Colors.grey.shade500,
                                                // width: 5.0,
                                              ),
                                            ),
                                            alignment: Alignment.center,
                                            height: 47,
                                            width: 47,
                                            child: Center(
                                              child: ClipOval(
                                                // borderRadius:
                                                // BorderRadius.circular(10),
                                                child: CachedNetworkImage(
                                                  // width: 60,
                                                  imageUrl: liveS
                                                      .liveScore.team2Image,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      CircularProgressIndicator(),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Icon(Icons.error),
                                                ),
                                              ),
                                            ),
                                          ),
                                          SizedBox(width: 5.0),
                                          SizedBox(
                                            width:
                                                SizeConfig.screenWidth / 1.98,
                                            child: Text(
                                              liveS.liveScore.score.team2,
                                              maxLines: 2,
                                              style: TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ),
                                          SizedBox(width: 3.0),
                                          (liveS.score2 != null)
                                              ? Text(
                                                  liveS.score2,
                                                  style: TextStyle(
                                                      color: Colors.black,
                                                      fontSize: SizeConfig
                                                              .blockSizeVertical *
                                                          2.7),
                                                )
                                              : Text('Waiting'),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 9,
                                      ),
                                      if (liveS.liveScore.stats.data
                                              .tossWinnerTeam !=
                                          null && liveS.liveScore.stats.data.tossWinnerTeam!='no toss')
                                        Text.rich(
                                          TextSpan(children: [
                                            TextSpan(
                                                text: liveS.liveScore.stats.data
                                                    .tossWinnerTeam
                                                    .toString(),
                                                style: TextStyle(
                                                    color: Color(0xfffe0813))),
                                            TextSpan(
                                                text: ' won the toss.',
                                                style: TextStyle(
                                                    color: Colors.black)),
                                          ]),
                                        ),
                                      if (liveS.liveScore.stats.data
                                              .manOfTheMatch !=
                                          null)
                                        Text.rich(
                                          TextSpan(children: [
                                            TextSpan(
                                                text: liveS.liveScore.stats.data
                                                    .manOfTheMatch.name
                                                    .toString(),
                                                style: TextStyle(
                                                    color: Color(0xfffe0813))),
                                            TextSpan(
                                                text:
                                                    ' was the Man Of The Match.',
                                                style: TextStyle(
                                                    color: Colors.black)),
                                          ]),
                                        ),
                                      if (liveS.liveScore.stats.data.winnerTeam !=
                                          null)
                                        (liveS.liveScore.stats.data.winnerTeam.contains(liveS.secondInningTeam))
                                            ?Text.rich(
                                          TextSpan(children: [
                                            TextSpan(
                                                text: liveS.liveScore.stats.data
                                                    .winnerTeam
                                                    .toString(),
                                                style: TextStyle(
                                                    color: Color(0xfffe0813))),
                                            TextSpan(
                                                text: ' won by ' +
                                                    liveS.diffWick.toString() +
                                                    ' wickets.',
                                                style: TextStyle(
                                                    color: Colors.black)),
                                          ]),
                                        )
                                            : Text.rich(
                                          TextSpan(children: [
                                            TextSpan(
                                                text: liveS.liveScore.stats.data
                                                    .winnerTeam
                                                    .toString(),
                                                style: TextStyle(
                                                    color: Color(0xfffe0813))),
                                            TextSpan(
                                                text: ' won by ' +
                                                    liveS.diff.toString() +
                                                    ' runs.',
                                                style: TextStyle(
                                                    color: Colors.black)),
                                          ]),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(height: 10.0),

                              // Card(
                              //   elevation: 10.0,
                              //   child: Column(
                              //     children: [
                              //       Container(
                              //         color: Colors.white,
                              //         height: SizeConfig.blockSizeVertical * 28,
                              //         child: Center(
                              //           child: Column(
                              //             mainAxisAlignment: MainAxisAlignment.center,
                              //             crossAxisAlignment: CrossAxisAlignment
                              //                 .center,
                              //             children: [
                              //               (liveS.liveScore.stats.data
                              //                   .manOfTheMatch==null && (liveS.liveScore.stats.data
                              //                   .bowling==null || liveS.liveScore.stats.data
                              //                   .bowling.isEmpty))?Row(
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment.center,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Icon(Icons.circle,color: Colors.black,size: 10,),
                              //                   SizedBox(width: 5.0,),
                              //                   Text('Match Starting Soon',style: TextStyle(color: Colors.black),),
                              //                 ],
                              //               ):(liveS.liveScore.stats.data
                              //                   .manOfTheMatch==null)?
                              //               Row(
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment.center,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Icon(Icons.circle,color: Colors.red,size: 10,),
                              //                   SizedBox(width: 5.0,),
                              //                   Text('Live',style: TextStyle(color: Colors.red),),
                              //                 ],
                              //               ):Row(
                              //                 mainAxisAlignment:
                              //                 MainAxisAlignment.center,
                              //                 crossAxisAlignment:
                              //                 CrossAxisAlignment.center,
                              //                 children: [
                              //                   Icon(Icons.circle,color: Colors.grey,size: 10,),
                              //                   SizedBox(width: 5.0,),
                              //                   Text('Match date: ${liveS.liveScore.matchDate.toString()}',style: TextStyle(fontSize: 15),),
                              //                 ],
                              //               ),
                              //               // if( liveS.liveScore.stats.data
                              //               //     .manOfTheMatch!=null)Row(
                              //               //   mainAxisAlignment:
                              //               //   MainAxisAlignment.center,
                              //               //   crossAxisAlignment:
                              //               //   CrossAxisAlignment.center,
                              //               //   children: [
                              //               //     Icon(Icons.circle,color: Colors.grey,size: 10,),
                              //               //     SizedBox(width: 5.0,),
                              //               //     Text('Match date: ${liveS.liveScore.matchDate.toString()}',style: TextStyle(fontSize: 15),),
                              //               //   ],
                              //               // ),
                              //               Container(
                              //                 height: SizeConfig.blockSizeVertical *
                              //                     22,
                              //                 decoration: BoxDecoration(
                              //                     color: Colors.white,
                              //                     borderRadius: BorderRadius.only(
                              //                         topRight: Radius.circular(12),
                              //                         topLeft: Radius.circular(12))),
                              //                 child: Center(
                              //                   child: Row(
                              //                     mainAxisAlignment:
                              //                     MainAxisAlignment.center,
                              //                     crossAxisAlignment:
                              //                     CrossAxisAlignment.center,
                              //                     children: [
                              //                       Container(
                              //                         child: Column(
                              //                           crossAxisAlignment:
                              //                           CrossAxisAlignment.center,
                              //                           mainAxisAlignment:
                              //                           MainAxisAlignment.center,
                              //                           children: [
                              //                             SizedBox(
                              //                               width: SizeConfig.blockSizeHorizontal * 38,
                              //                               height: SizeConfig
                              //                                   .blockSizeHorizontal *10,
                              //                               child: Text(
                              //                                 liveS.liveScore.score
                              //                                     .team1,
                              //                                 maxLines: 2,
                              //                                 style: TextStyle(
                              //                                     color: Colors
                              //                                         .black),
                              //                               ),
                              //                             ),
                              //                             SizedBox(
                              //                               height: SizeConfig
                              //                                   .blockSizeVertical *
                              //                                   1,
                              //                             ),
                              //                             Row(
                              //                               crossAxisAlignment:
                              //                               CrossAxisAlignment
                              //                                   .center,
                              //                               children: [
                              //                                 CircleAvatar(
                              //                                   backgroundColor: Colors.grey,
                              //                                   radius: 45,
                              //                                   child: Container(
                              //                                     decoration: BoxDecoration(
                              //                                       color:Colors.white,
                              //                                       shape: BoxShape.circle,
                              //                                     ),
                              //                                     child: ClipOval(
                              //                                       child: CachedNetworkImage(
                              //                                         width: 88,
                              //                                         height: 88,
                              //                                         imageUrl: liveS
                              //                                             .liveScore
                              //                                             .team1Image,
                              //                                         fit: BoxFit.cover,
                              //                                         placeholder: (
                              //                                             context,
                              //                                             url) =>
                              //                                             Center(child: CircularProgressIndicator()),
                              //                                         errorWidget:
                              //                                             (context, url,
                              //                                             error) =>
                              //                                             Icon(Icons
                              //                                                 .error),
                              //                                       ),
                              //                                     ),
                              //                                   ),
                              //                                 ),
                              //                                 // SizedBox(
                              //                                 //   width: SizeConfig
                              //                                 //           .blockSizeHorizontal *
                              //                                 //       1.5,
                              //                                 // ),
                              //                                 SizedBox(
                              //                                   width: 5,
                              //                                 ),
                              //                                 Column(children: [
                              //                                   (liveS.score1 !=
                              //                                       null)
                              //                                       ? Text(
                              //                                     liveS.score1,
                              //                                     style: TextStyle(
                              //                                         color: Colors
                              //                                             .black,
                              //                                         fontSize:
                              //                                         SizeConfig
                              //                                             .blockSizeVertical *
                              //                                             2.7),
                              //                                   )
                              //                                       : Text('Waiting'),
                              //                                   // Text(
                              //                                   //   "(34.1)",
                              //                                   //   style: TextStyle(
                              //                                   //       // fontSize: SizeConfig.blockSizeVertical * 2.7
                              //                                   //       ),
                              //                                   // )
                              //                                 ])
                              //                               ],
                              //                             ),
                              //                           ],
                              //                         ),
                              //                       ),
                              //                       SizedBox(
                              //                         width:
                              //                         SizeConfig.blockSizeVertical *
                              //                             2,
                              //                       ),
                              //                       Container(
                              //                         width: 1,
                              //                         height:
                              //                         SizeConfig.blockSizeVertical *
                              //                             13,
                              //                         color: Colors.grey,
                              //                       ),
                              //                       SizedBox(
                              //                         width:
                              //                         SizeConfig.blockSizeVertical *
                              //                             2,
                              //                       ),
                              //                       Column(
                              //                         crossAxisAlignment:
                              //                         CrossAxisAlignment.center,
                              //                         mainAxisAlignment:
                              //                         MainAxisAlignment.center,
                              //                         children: [
                              //                           SizedBox(
                              //                             width: SizeConfig
                              //                                 .blockSizeHorizontal *
                              //                                 38,
                              //                             height: SizeConfig
                              //                                 .blockSizeHorizontal *10,
                              //                             child: Text(
                              //                               liveS.liveScore.score
                              //                                   .team2,
                              //                               style: TextStyle(
                              //                                   color: Colors.black),
                              //                             ),
                              //                           ),
                              //                           SizedBox(
                              //                             height: SizeConfig
                              //                                 .blockSizeVertical *
                              //                                 1,
                              //                           ),
                              //                           Row(
                              //                             crossAxisAlignment:
                              //                             CrossAxisAlignment.center,
                              //                             children: [
                              //                               Column(children: [
                              //                                 (liveS.score2 !=
                              //                                     null)
                              //                                     ? Text(
                              //                                   liveS.score2,
                              //                                   style: TextStyle(
                              //                                       color: Colors
                              //                                           .black,
                              //                                       fontSize:
                              //                                       SizeConfig
                              //                                           .blockSizeVertical *
                              //                                           2.7),
                              //                                 )
                              //                                     : Text('Waiting'),
                              //                                 // Text(
                              //                                 //   "(34.1)",
                              //                                 //   style: TextStyle(
                              //                                 //       // fontSize: SizeConfig.blockSizeVertical * 2.7
                              //                                 //       ),
                              //                                 // )
                              //                               ]),
                              //                               SizedBox(
                              //                                 width: 5,
                              //                               ),
                              //                               CircleAvatar(
                              //                                 backgroundColor: Colors.grey,
                              //                                 radius: 45,
                              //                                 child: Container(
                              //                                   decoration: BoxDecoration(
                              //                                     color:Colors.white,
                              //                                     shape: BoxShape.circle,
                              //                                   ),
                              //                                   child: ClipOval(
                              //                                     child: CachedNetworkImage(
                              //                                       width: 88,
                              //                                       height: 88,
                              //                                       imageUrl: liveS
                              //                                           .liveScore
                              //                                           .team2Image,
                              //                                       fit: BoxFit.cover,
                              //                                       placeholder: (
                              //                                           context,
                              //                                           url) =>
                              //                                           Center(child: CircularProgressIndicator()),
                              //                                       errorWidget: (
                              //                                           context,
                              //                                           url, error) =>
                              //                                           Icon(Icons
                              //                                               .error),
                              //                                     ),
                              //                                   ),
                              //                                 ),
                              //                               ),
                              //                             ],
                              //                           ),
                              //                         ],
                              //                       ),
                              //                     ],
                              //                   ),
                              //                 ),
                              //               ),
                              //               // Container(
                              //               //   // margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                              //               //   padding: EdgeInsets.symmetric(
                              //               //       horizontal:
                              //               //           SizeConfig.blockSizeHorizontal *
                              //               //               5),
                              //               //   height: SizeConfig.blockSizeVertical * 5,
                              //               //   decoration: BoxDecoration(
                              //               //       color: Colors.grey[200],
                              //               //       borderRadius: BorderRadius.only(
                              //               //           bottomRight: Radius.circular(12),
                              //               //           bottomLeft: Radius.circular(12))),
                              //               //   child: Row(
                              //               //     mainAxisAlignment:
                              //               //         MainAxisAlignment.spaceEvenly,
                              //               //     children: [
                              //               //       CircleAvatar(
                              //               //         radius:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 2,
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //       Container(
                              //               //         height:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         width:
                              //               //             SizeConfig.blockSizeVertical *
                              //               //                 4,
                              //               //         decoration: BoxDecoration(
                              //               //           // borderRadius: BorderRadius.circular(50),
                              //               //           shape: BoxShape.circle,
                              //               //           border: Border.all(
                              //               //               color: Colors.pink, width: 3),
                              //               //         ),
                              //               //         child: Center(
                              //               //           child: Text("1"),
                              //               //         ),
                              //               //       ),
                              //               //     ],
                              //               //   ),
                              //               // )
                              //             ],
                              //           ),
                              //         ),
                              //       ),
                              //       Padding(
                              //         padding: const EdgeInsets.only(left: 15.0),
                              //         child: Column(
                              //           crossAxisAlignment: CrossAxisAlignment.start,
                              //           mainAxisAlignment: MainAxisAlignment.start,
                              //           children: [
                              //             // if (liveS.liveScore.score.score != null)
                              //             //   Center(
                              //             //     child: Text(
                              //             //       liveS.liveScore.team1,
                              //             //       style: TextStyle(color: Colors.black),
                              //             //     ),
                              //             //   ),
                              //             // if (liveS.liveScore.score.score != null)
                              //             //   Center(
                              //             //     child: Text(
                              //             //       'VS',
                              //             //       style: TextStyle(color: Colors.black),
                              //             //     ),
                              //             //   ),
                              //             // if (liveS.liveScore.score.score != null)
                              //             //   Center(
                              //             //     child: Text(
                              //             //       liveS.liveScore.team2,
                              //             //       style: TextStyle(color: Colors.black),
                              //             //     ),
                              //             //   ),
                              //             // SizedBox(
                              //             //   height: 5,
                              //             // ),
                              //             if (liveS.liveScore.stats.data
                              //                 .tossWinnerTeam !=
                              //                 null)
                              //               Text.rich(
                              //                 TextSpan(
                              //                   children: [
                              //                     TextSpan(text:
                              //                         liveS.liveScore.stats.data
                              //                             .tossWinnerTeam
                              //                             .toString(),
                              //                         style: TextStyle(
                              //                             color: Color(0xfffe0813))),
                              //                     TextSpan(text:
                              //                     ' won the toss.',
                              //                         style: TextStyle(
                              //                             color: Colors.black)),
                              //                   ]
                              //                 ),
                              //               ),
                              //
                              //             if (liveS
                              //                 .liveScore.stats.data.manOfTheMatch !=
                              //                 null)
                              //               Text.rich(
                              //                 TextSpan(
                              //                     children: [
                              //                       TextSpan(text:
                              //                       liveS.liveScore.stats.data
                              //                           .manOfTheMatch.name
                              //                           .toString(),
                              //                           style: TextStyle(
                              //                               color: Color(0xfffe0813))),
                              //                       TextSpan(text:
                              //                       ' was the Man Of The Match.',
                              //                           style: TextStyle(
                              //                               color: Colors.black)),
                              //                     ]
                              //                 ),
                              //               ),
                              //               // Text(
                              //               //     'Man Of The Match : ' +
                              //               //         liveS.liveScore.stats.data
                              //               //             .manOfTheMatch.name
                              //               //             .toString(),
                              //               //     style: TextStyle(
                              //               //         color: Colors.black)),
                              //             if (liveS.liveScore.stats.data.winnerTeam !=
                              //                 null)
                              //               Text.rich(
                              //                 TextSpan(
                              //                     children: [
                              //                       TextSpan(text:
                              //                       liveS.liveScore.stats.data.winnerTeam
                              //                           .toString(),
                              //                           style: TextStyle(
                              //                               color: Color(0xfffe0813))),
                              //                       TextSpan(text:
                              //                       ' won by '+liveS.diff.toString()+' runs.',
                              //                           style: TextStyle(color: Colors.black)),
                              //                     ]
                              //                 ),
                              //               ),
                              //               // Text(liveS.liveScore.stats.data.winnerTeam
                              //               //     .toString() + ' won by '+liveS.diff.toString()+' runs.',
                              //               //     style: TextStyle(color: Colors.black)),
                              //             if (liveS.liveScore.stats.data.winnerTeam !=
                              //                 null)
                              //               SizedBox(height: 10.0,)
                              //           ],
                              //         ),
                              //       ),
                              //       SizedBox(
                              //         height: 5.0,
                              //       ),
                              //     ],
                              //   ),
                              // ),
                              // SizedBox(height: 10.0),

                              Card(
                                elevation: 2.0,
                                child: Column(
                                  children: [
                                    //team info
                                    if (liveS
                                        .liveScore.stats.data.team.isNotEmpty)
                                      if (liveS.liveScore.stats.data.team !=
                                          null)
                                        if (liveS.liveScore.stats.data.team[0]
                                                .players.length >=
                                            1)
                                          Container(
                                            // color: ( liveS.liveScore.stats.data.team[0].name
                                            //     .toString().contains( liveS.liveScore.score.team1.toString()))
                                            //     ?Colors.grey.shade100:Colors.white,
                                            color: Colors.grey.shade50,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: ExpansionTile(
                                                title: Text(
                                                    liveS.liveScore.stats.data
                                                            .team[0].name
                                                            .toString() +
                                                        '\'s Team:',
                                                    style: TextStyle(
                                                        fontSize: 16)),
                                                children: [
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 15.0),
                                                    child: ListView.builder(
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: liveS
                                                          .liveScore
                                                          .stats
                                                          .data
                                                          .team[0]
                                                          .players
                                                          .length,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Text(
                                                                liveS
                                                                    .liveScore
                                                                    .stats
                                                                    .data
                                                                    .team[0]
                                                                    .players[
                                                                        index]
                                                                    .name
                                                                    .toString(),
                                                                style: TextStyle(
                                                                    fontSize:
                                                                        15,
                                                                    color: Color(
                                                                        0xfffe0813))),
                                                            if (index <
                                                                liveS
                                                                        .liveScore
                                                                        .stats
                                                                        .data
                                                                        .team[0]
                                                                        .players
                                                                        .length -
                                                                    1)
                                                              SizedBox(
                                                                  width: SizeConfig
                                                                          .screenWidth /
                                                                      1.24,
                                                                  child:
                                                                      Divider(color: Color(0xffcccccc),)),
                                                          ],
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                    if (liveS
                                        .liveScore.stats.data.team.isNotEmpty)
                                      if (liveS.liveScore.stats.data.team !=
                                          null)
                                        if (liveS.liveScore.stats.data.team[1]
                                                .players.length >=
                                            2)
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                left: 10.0),
                                            child: ExpansionTile(
                                              title: Text(
                                                  liveS.liveScore.stats.data
                                                          .team[1].name
                                                          .toString() +
                                                      '\'s Team:',
                                                  style:
                                                      TextStyle(fontSize: 16)),
                                              children: [
                                                SizedBox(
                                                  height: 5.0,
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                          left: 15.0),
                                                  child: ListView.builder(
                                                    physics:
                                                        NeverScrollableScrollPhysics(),
                                                    shrinkWrap: true,
                                                    itemCount: liveS
                                                        .liveScore
                                                        .stats
                                                        .data
                                                        .team[1]
                                                        .players
                                                        .length,
                                                    itemBuilder:
                                                        (context, index) {
                                                      return Column(
                                                        crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                        mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                        children: [
                                                          Text(
                                                            liveS
                                                                .liveScore
                                                                .stats
                                                                .data
                                                                .team[1]
                                                                .players[index]
                                                                .name
                                                                .toString(),
                                                            style: TextStyle(
                                                                fontSize: 15,
                                                                color: Color(
                                                                    0xfffe0813)),
                                                          ),
                                                          if (index <
                                                              liveS
                                                                      .liveScore
                                                                      .stats
                                                                      .data
                                                                      .team[1]
                                                                      .players
                                                                      .length -
                                                                  1)
                                                            SizedBox(
                                                                width: SizeConfig
                                                                        .screenWidth /
                                                                    1.24,
                                                                child:
                                                                    Divider(color: Color(0xffcccccc))),
                                                        ],
                                                      );
                                                    },
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: 5.0,
                                                ),
                                              ],
                                            ),
                                          ),

                                    //batting
                                    if (liveS.liveScore.stats.data.batting
                                        .isNotEmpty)
                                      if (liveS.liveScore.stats.data.batting !=
                                          null)
                                        if (liveS.liveScore.stats.data
                                            .batting[0].scores.isNotEmpty)
                                          Container(
                                            // color: (  liveS.liveScore.stats.data.batting[0]
                                            //     .title.toString().contains( liveS.liveScore.score.team1.toString()))
                                            //     ?Colors.grey.shade100:Colors.white,
                                            color: Colors.grey.shade50,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: ExpansionTile(
                                                title: Text(
                                                  liveS.liveScore.stats.data
                                                      .batting[0].title
                                                      .toString(),
                                                  style:
                                                  TextStyle(fontSize: 16),
                                                ),
                                                children: [
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                  Padding(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        left: 15.0),
                                                    child: ListView.builder(
                                                      physics:
                                                      NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: liveS
                                                          .liveScore
                                                          .stats
                                                          .data
                                                          .batting[0]
                                                          .scores
                                                          .length +
                                                          1,
                                                      itemBuilder:
                                                          (context, index) {
                                                        if (index == 0) {
                                                          return Padding(
                                                            padding:
                                                            const EdgeInsets
                                                                .only(
                                                                right: 30.0,
                                                                bottom: 10),
                                                            child: Row(
                                                              mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                              children: [
                                                                Text(
                                                                  'Batsman',
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                      15,
                                                                      color: Color(
                                                                          0xff565656)),
                                                                ),
                                                                Text('Runs',
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                        15,
                                                                        color: Color(
                                                                            0xff565656))),
                                                                // Row(
                                                                //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                                //   children: [
                                                                //     Text('R',style: TextStyle(color: Colors.black)),
                                                                //     Text('B',style: TextStyle(color: Colors.black)),
                                                                //     Text('4s',style: TextStyle(color: Colors.black)),
                                                                //     Text('6s',style: TextStyle(color: Colors.black)),
                                                                //   ],
                                                                // ),
                                                              ],
                                                            ),
                                                          );
                                                        } else {
                                                          index--;
                                                          return Column(
                                                            crossAxisAlignment:
                                                            CrossAxisAlignment
                                                                .start,
                                                            mainAxisAlignment:
                                                            MainAxisAlignment
                                                                .start,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                const EdgeInsets
                                                                    .only(
                                                                    right:
                                                                    40.0),
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                                  children: [
                                                                    Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .batting[
                                                                        0]
                                                                            .scores[
                                                                        index]
                                                                            .batsman
                                                                            .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                            15,fontWeight: FontWeight.bold,
                                                                            color:
                                                                            Color(0xfffe0813))),
                                                                    Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .batting[
                                                                        0]
                                                                            .scores[
                                                                        index]
                                                                            .r
                                                                            .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                            15,fontWeight: FontWeight.bold,
                                                                            color:
                                                                            Color(0xff565656))),
                                                                  ],
                                                                ),
                                                              ),
                                                              // Text('Dismissal : ' +
                                                              //     liveS
                                                              //         .liveScore
                                                              //         .stats
                                                              //         .data
                                                              //         .batting[0]
                                                              //         .scores[index]
                                                              //         .dismissal
                                                              //         .toString(),style: TextStyle(color: Colors.black)),
                                                              if (liveS
                                                                  .liveScore
                                                                  .stats
                                                                  .data
                                                                  .batting[0] !=
                                                                  null)
                                                                Padding(
                                                                  padding: const EdgeInsets
                                                                      .only(
                                                                      right:
                                                                      15.0),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                    MainAxisAlignment
                                                                        .spaceBetween,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Icon(
                                                                            Icons.circle,
                                                                            size:
                                                                            7,
                                                                            color:
                                                                            Color(0xfffe0813),
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                            10.0,
                                                                          ),
                                                                          (liveS.liveScore.stats.data.batting[0].scores[index].dismissalInfo.toString().length < 32)
                                                                              ? Text(liveS.liveScore.stats.data.batting[0].scores[index].dismissalInfo.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656)))
                                                                              : Text(liveS.liveScore.stats.data.batting[0].scores[index].dismissalInfo.toString().substring(0, 32), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                        ],
                                                                      ),
                                                                      Text(
                                                                          '( ' +
                                                                              liveS.liveScore.stats.data.batting[0].scores[index].b
                                                                                  .toString() +
                                                                              ' Balls )',
                                                                          style: TextStyle(
                                                                              fontSize: 14,
                                                                              color: Color(0xff565656))),
                                                                    ],
                                                                  ),
                                                                ),
                                                              SizedBox(
                                                                height: 5.0,
                                                              ),
                                                              SizedBox(
                                                                width: SizeConfig
                                                                    .blockSizeHorizontal *
                                                                    60,
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                                  children: [
                                                                    Text.rich(
                                                                        TextSpan(
                                                                            children: [
                                                                              TextSpan(text: '4s',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                              TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[0].scores[index].the4S} )',style: TextStyle(
                                                                                  color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                            ]
                                                                        )
                                                                    ),
                                                                    // Text(
                                                                    //   '4s (${liveS.liveScore.stats.data.batting[1].scores[index].the4S})',
                                                                    //   style: TextStyle(
                                                                    //       color: Color(
                                                                    //           0xff565656),
                                                                    //       fontSize:
                                                                    //           13),
                                                                    // ),
                                                                    Text.rich(
                                                                        TextSpan(
                                                                            children: [
                                                                              TextSpan(text: '6s',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                              TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[0].scores[index].the6S} )',style: TextStyle(
                                                                                  color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                            ]
                                                                        )
                                                                    ),
                                                                    // Text(
                                                                    //     '6s (${liveS.liveScore.stats.data.batting[1].scores[index].the6S})',
                                                                    //     style: TextStyle(
                                                                    //         color:
                                                                    //             Color(0xff565656),
                                                                    //         fontSize: 13)),
                                                                    Text.rich(
                                                                        TextSpan(
                                                                            children: [
                                                                              TextSpan(text: 'SR',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                              TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[0].scores[index].sr} )',style: TextStyle(
                                                                                  color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                            ]
                                                                        )
                                                                    ),
                                                                    // Text(
                                                                    //     'SR (${liveS.liveScore.stats.data.batting[1].scores[index].sr})',
                                                                    //     style: TextStyle(
                                                                    //         color:
                                                                    //             Color(0xff565656),
                                                                    //         fontSize: 13)),
                                                                  ],
                                                                ),
                                                              ),
                                                              if (index <
                                                                  liveS
                                                                      .liveScore
                                                                      .stats
                                                                      .data
                                                                      .batting[0]
                                                                      .scores
                                                                      .length -
                                                                      1)
                                                                SizedBox(
                                                                  width: SizeConfig
                                                                      .screenWidth /
                                                                      1.24,
                                                                  child:
                                                                  Divider(color: Color(0xffcccccc),),),
                                                            ],
                                                          );
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                    if (liveS.liveScore.stats.data.batting
                                        .isNotEmpty)
                                      if (liveS.liveScore.stats.data.batting !=
                                          null)
                                        if (liveS.liveScore.stats.data.batting
                                                .length >
                                            1)
                                          if (liveS.liveScore.stats.data
                                              .batting[1].scores.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: ExpansionTile(
                                                title: Text(
                                                  liveS.liveScore.stats.data
                                                      .batting[1].title
                                                      .toString(),
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                children: [
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 15.0),
                                                    child: ListView.builder(
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: liveS
                                                              .liveScore
                                                              .stats
                                                              .data
                                                              .batting[1]
                                                              .scores
                                                              .length +
                                                          1,
                                                      itemBuilder:
                                                          (context, index) {
                                                        if (index == 0) {
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    right: 30.0,
                                                                    bottom: 10),
                                                            child: Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Text(
                                                                  'Batsman',
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          15,
                                                                      color: Color(
                                                                          0xff565656)),
                                                                ),
                                                                Text('Runs',
                                                                    style: TextStyle(
                                                                        fontSize:
                                                                            15,
                                                                        color: Color(
                                                                            0xff565656))),
                                                                // Row(
                                                                //   mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                                //   children: [
                                                                //     Text('R',style: TextStyle(color: Colors.black)),
                                                                //     Text('B',style: TextStyle(color: Colors.black)),
                                                                //     Text('4s',style: TextStyle(color: Colors.black)),
                                                                //     Text('6s',style: TextStyle(color: Colors.black)),
                                                                //   ],
                                                                // ),
                                                              ],
                                                            ),
                                                          );
                                                        } else {
                                                          index--;
                                                          return Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            mainAxisAlignment:
                                                                MainAxisAlignment
                                                                    .start,
                                                            children: [
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                            .only(
                                                                        right:
                                                                            40.0),
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .batting[
                                                                                1]
                                                                            .scores[
                                                                                index]
                                                                            .batsman
                                                                            .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                15,fontWeight: FontWeight.bold,
                                                                            color:
                                                                                Color(0xfffe0813))),
                                                                    Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .batting[
                                                                                1]
                                                                            .scores[
                                                                                index]
                                                                            .r
                                                                            .toString(),
                                                                        style: TextStyle(
                                                                            fontSize:
                                                                                15,fontWeight: FontWeight.bold,
                                                                            color:
                                                                                Color(0xff565656))),
                                                                  ],
                                                                ),
                                                              ),
                                                              // Text('Dismissal : ' +
                                                              //     liveS
                                                              //         .liveScore
                                                              //         .stats
                                                              //         .data
                                                              //         .batting[0]
                                                              //         .scores[index]
                                                              //         .dismissal
                                                              //         .toString(),style: TextStyle(color: Colors.black)),
                                                              if (liveS
                                                                      .liveScore
                                                                      .stats
                                                                      .data
                                                                      .batting[1] !=
                                                                  null)
                                                                Padding(
                                                                  padding: const EdgeInsets
                                                                          .only(
                                                                      right:
                                                                          15.0),
                                                                  child: Row(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .spaceBetween,
                                                                    children: [
                                                                      Row(
                                                                        children: [
                                                                          Icon(
                                                                            Icons.circle,
                                                                            size:
                                                                                7,
                                                                            color:
                                                                                Color(0xfffe0813),
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                10.0,
                                                                          ),
                                                                          (liveS.liveScore.stats.data.batting[1].scores[index].dismissalInfo.toString().length < 32)
                                                                              ? Text(liveS.liveScore.stats.data.batting[1].scores[index].dismissalInfo.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656)))
                                                                              : Text(liveS.liveScore.stats.data.batting[1].scores[index].dismissalInfo.toString().substring(0, 32), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                        ],
                                                                      ),
                                                                      Text(
                                                                          '( ' +
                                                                              liveS.liveScore.stats.data.batting[1].scores[index].b
                                                                                  .toString() +
                                                                              ' Balls )',
                                                                          style: TextStyle(
                                                                              fontSize: 14,
                                                                              color: Color(0xff565656))),
                                                                    ],
                                                                  ),
                                                                ),
                                                              SizedBox(
                                                                height: 5.0,
                                                              ),
                                                              SizedBox(
                                                                width: SizeConfig
                                                                        .blockSizeHorizontal *
                                                                    60,
                                                                child: Row(
                                                                  mainAxisAlignment:
                                                                      MainAxisAlignment
                                                                          .spaceBetween,
                                                                  children: [
                                                                    Text.rich(
                                                                      TextSpan(
                                                                        children: [
                                                                          TextSpan(text: '4s',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                          TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[1].scores[index].the4S} )',style: TextStyle(
                                                                              color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                        ]
                                                                      )
                                                                    ),
                                                                    // Text(
                                                                    //   '4s (${liveS.liveScore.stats.data.batting[1].scores[index].the4S})',
                                                                    //   style: TextStyle(
                                                                    //       color: Color(
                                                                    //           0xff565656),
                                                                    //       fontSize:
                                                                    //           13),
                                                                    // ),
                                                                    Text.rich(
                                                                        TextSpan(
                                                                            children: [
                                                                              TextSpan(text: '6s',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                              TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[1].scores[index].the6S} )',style: TextStyle(
                                                                                  color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                            ]
                                                                        )
                                                                    ),
                                                                    // Text(
                                                                    //     '6s (${liveS.liveScore.stats.data.batting[1].scores[index].the6S})',
                                                                    //     style: TextStyle(
                                                                    //         color:
                                                                    //             Color(0xff565656),
                                                                    //         fontSize: 13)),
                                                                    Text.rich(
                                                                        TextSpan(
                                                                            children: [
                                                                              TextSpan(text: 'SR',style:  TextStyle( color: Color(0xff565656), fontSize: 13),),
                                                                              TextSpan(text: ' ( ${liveS.liveScore.stats.data.batting[1].scores[index].sr} )',style: TextStyle(
                                                                                  color: Color(0xff08255d), fontSize: 13,fontWeight: FontWeight.bold) ),
                                                                            ]
                                                                        )
                                                                    ),
                                                                    // Text(
                                                                    //     'SR (${liveS.liveScore.stats.data.batting[1].scores[index].sr})',
                                                                    //     style: TextStyle(
                                                                    //         color:
                                                                    //             Color(0xff565656),
                                                                    //         fontSize: 13)),
                                                                  ],
                                                                ),
                                                              ),
                                                              if (index <
                                                                  liveS
                                                                          .liveScore
                                                                          .stats
                                                                          .data
                                                                          .batting[
                                                                              1]
                                                                          .scores
                                                                          .length -
                                                                      1)
                                                                SizedBox(
                                                                    width: SizeConfig
                                                                            .screenWidth /
                                                                        1.24,
                                                                    child:
                                                                        Divider(color: Color(0xffcccccc),),),
                                                            ],
                                                          );
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                ],
                                              ),
                                            ),

                                    // previous ui expansion tile
                                    // if (liveS.liveScore.stats.data.batting.isNotEmpty)
                                    //   ExpansionTile(
                                    //     title: Text(
                                    //       liveS.liveScore.stats.data.batting[1].title
                                    //           .toString(),
                                    //       style: TextStyle(fontSize: 18),
                                    //     ),
                                    //     children: [
                                    //       SizedBox(
                                    //         height: 5.0,
                                    //       ),
                                    //       Padding(
                                    //         padding: const EdgeInsets.only(
                                    //             left: 15.0),
                                    //         child: ListView.builder(
                                    //           physics: NeverScrollableScrollPhysics(),
                                    //           shrinkWrap: true,
                                    //           itemCount: liveS.liveScore.stats.data
                                    //               .batting[1].scores.length,
                                    //           itemBuilder: (context, index) {
                                    //             return Column(
                                    //               crossAxisAlignment:
                                    //               CrossAxisAlignment.start,
                                    //               mainAxisAlignment:
                                    //               MainAxisAlignment.start,
                                    //               children: [
                                    //                 Text('Batsman : ' +
                                    //                     liveS
                                    //                         .liveScore
                                    //                         .stats
                                    //                         .data
                                    //                         .batting[1]
                                    //                         .scores[index]
                                    //                         .batsman
                                    //                         .toString()),
                                    //                 Text('Dismissal : ' +
                                    //                     liveS
                                    //                         .liveScore
                                    //                         .stats
                                    //                         .data
                                    //                         .batting[1]
                                    //                         .scores[index]
                                    //                         .dismissal
                                    //                         .toString()),
                                    //                 Text('Dismissal Info : ' +
                                    //                     liveS
                                    //                         .liveScore
                                    //                         .stats
                                    //                         .data
                                    //                         .batting[1]
                                    //                         .scores[index]
                                    //                         .dismissalInfo
                                    //                         .toString()),
                                    //                 SizedBox(
                                    //                   height: 5.0,
                                    //                 ),
                                    //               ],
                                    //             );
                                    //           },
                                    //         ),
                                    //       ),
                                    //       SizedBox(
                                    //         height: 5.0,
                                    //       ),
                                    //     ],
                                    //   ),

                                    // if (liveS.liveScore.stats.data.batting.isNotEmpty)
                                    // Divider(),

                                    //bowling

                                    //bowling
                                    if (liveS.liveScore.stats.data.bowling
                                        .isNotEmpty)
                                      if (liveS.liveScore.stats.data.bowling !=
                                          null)
                                        if (liveS.liveScore.stats.data
                                            .bowling[0].scores.isNotEmpty)
                                          Container(
                                            // color: ( liveS.liveScore.stats.data.bowling[0]
                                            //     .title.toString().contains( liveS.liveScore.score.team1.toString()))
                                            //     ?Colors.grey.shade100:Colors.white,
                                            color: Colors.grey.shade50,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: ExpansionTile(
                                                title: Text(
                                                  liveS.liveScore.stats.data
                                                      .bowling[0].title
                                                      .toString(),
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                children: [
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 15.0),
                                                    child: ListView.builder(
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: liveS
                                                              .liveScore
                                                              .stats
                                                              .data
                                                              .bowling[0]
                                                              .scores
                                                              .length +
                                                          1,
                                                      itemBuilder:
                                                          (context, index) {
                                                        if (index == 0) {
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    bottom:
                                                                        10.0,
                                                                    right:
                                                                        10.0),
                                                            child: Row(
                                                              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                    flex: 1,
                                                                    child: Text(
                                                                      'Bolwer',
                                                                      style: TextStyle(
                                                                          color: Color(
                                                                              0xff565656),
                                                                          fontSize:
                                                                              15,fontWeight: FontWeight.bold),
                                                                    )),
                                                                Expanded(
                                                                  flex: 1,
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Overs',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Runs',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Wickets',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        } else {
                                                          index--;
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    bottom:
                                                                        10.0,
                                                                    right:
                                                                        10.0),
                                                            child: Column(
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    Expanded(
                                                                      flex: 1,
                                                                      child:
                                                                          Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .bowling[0]
                                                                            .scores[index]
                                                                            .bowler
                                                                            .toString(),
                                                                        style: TextStyle(fontWeight:FontWeight.bold ,
                                                                            fontSize:
                                                                                15,
                                                                            color:
                                                                                Color(0xfffe0813)),
                                                                      ),
                                                                    ),
                                                                    Expanded(
                                                                      flex: 1,
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          SizedBox(
                                                                            width:
                                                                                SizeConfig.blockSizeHorizontal * 4,
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Text(liveS.liveScore.stats.data.bowling[0].scores[index].o.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Text(liveS.liveScore.stats.data.bowling[0].scores[index].r.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                SizeConfig.blockSizeHorizontal * 4,
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Padding(
                                                                              padding: const EdgeInsets.only(left: 8.0),
                                                                              child: Text(liveS.liveScore.stats.data.bowling[0].scores[index].w.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                if (index <
                                                                    liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .bowling[
                                                                                0]
                                                                            .scores
                                                                            .length -
                                                                        1)
                                                                  SizedBox(
                                                                      width: SizeConfig
                                                                              .screenWidth /
                                                                          1.24,
                                                                      child:
                                                                          Divider(color: Color(0xffcccccc))),
                                                              ],
                                                            ),
                                                          );
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),

                                    if (liveS.liveScore.stats.data.bowling
                                        .isNotEmpty)
                                      if (liveS.liveScore.stats.data.bowling !=
                                          null)
                                        if (liveS.liveScore.stats.data.bowling
                                                .length >
                                            1)
                                          if (liveS.liveScore.stats.data
                                              .bowling[1].scores.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  left: 10.0),
                                              child: ExpansionTile(
                                                title: Text(
                                                  liveS.liveScore.stats.data
                                                      .bowling[1].title
                                                      .toString(),
                                                  style:
                                                      TextStyle(fontSize: 16),
                                                ),
                                                children: [
                                                  SizedBox(
                                                    height: 5.0,
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 15.0),
                                                    child: ListView.builder(
                                                      physics:
                                                          NeverScrollableScrollPhysics(),
                                                      shrinkWrap: true,
                                                      itemCount: liveS
                                                              .liveScore
                                                              .stats
                                                              .data
                                                              .bowling[1]
                                                              .scores
                                                              .length +
                                                          1,
                                                      itemBuilder:
                                                          (context, index) {
                                                        if (index == 0) {
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    bottom:
                                                                        10.0,
                                                                    right:
                                                                        10.0),
                                                            child: Row(
                                                              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                    flex: 1,
                                                                    child: Text(
                                                                      'Bolwer',
                                                                      style: TextStyle(fontWeight: FontWeight.bold,
                                                                          color: Color(
                                                                              0xff565656),
                                                                          fontSize:
                                                                              15),
                                                                    )),
                                                                Expanded(
                                                                  flex: 1,
                                                                  child: Row(
                                                                    children: [
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Overs',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Runs',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                      Expanded(
                                                                          flex:
                                                                              1,
                                                                          child: Text(
                                                                              'Wickets',
                                                                              style: TextStyle(color: Color(0xff565656), fontSize: 15))),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          );
                                                        } else {
                                                          index--;
                                                          return Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                        .only(
                                                                    bottom:
                                                                        10.0,
                                                                    right:
                                                                        10.0),
                                                            child: Column(
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    Expanded(
                                                                      flex: 1,
                                                                      child:
                                                                          Text(
                                                                        liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .bowling[1]
                                                                            .scores[index]
                                                                            .bowler
                                                                            .toString(),
                                                                        style: TextStyle(fontWeight: FontWeight.bold,
                                                                            fontSize:
                                                                                15,
                                                                            color:
                                                                                Color(0xfffe0813)),
                                                                      ),
                                                                    ),
                                                                    Expanded(
                                                                      flex: 1,
                                                                      child:
                                                                          Row(
                                                                        children: [
                                                                          SizedBox(
                                                                            width:
                                                                                SizeConfig.blockSizeHorizontal * 4,
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Text(liveS.liveScore.stats.data.bowling[1].scores[index].o.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Text(liveS.liveScore.stats.data.bowling[1].scores[index].r.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                SizeConfig.blockSizeHorizontal * 4,
                                                                          ),
                                                                          Expanded(
                                                                            flex:
                                                                                1,
                                                                            child:
                                                                                Padding(
                                                                              padding: const EdgeInsets.only(left: 8.0),
                                                                              child: Text(liveS.liveScore.stats.data.bowling[1].scores[index].w.toString(), style: TextStyle(fontSize: 15, color: Color(0xff565656))),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                                if (index <
                                                                    liveS
                                                                            .liveScore
                                                                            .stats
                                                                            .data
                                                                            .bowling[
                                                                                1]
                                                                            .scores
                                                                            .length -
                                                                        1)
                                                                  SizedBox(
                                                                      width: SizeConfig
                                                                              .screenWidth /
                                                                          1.24,
                                                                      child:
                                                                          Divider(color: Color(0xffcccccc))),
                                                              ],
                                                            ),
                                                          );
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                    // // previous ui expansion
                                    // if (liveS.liveScore.stats.data.bowling.isNotEmpty)
                                    //   ExpansionTile(
                                    //     title: Text(
                                    //         liveS.liveScore.stats.data.bowling[1]
                                    //             .title
                                    //             .toString(),
                                    //         style: TextStyle(fontSize: 18)),
                                    //     children: [
                                    //       SizedBox(
                                    //         height: 5.0,
                                    //       ),
                                    //       Padding(
                                    //         padding: const EdgeInsets.only(
                                    //             left: 15.0),
                                    //         child: ListView.builder(
                                    //           physics: NeverScrollableScrollPhysics(),
                                    //           shrinkWrap: true,
                                    //           itemCount: liveS.liveScore.stats.data
                                    //               .bowling[1].scores.length,
                                    //           itemBuilder: (context, index) {
                                    //             return Column(
                                    //               crossAxisAlignment:
                                    //               CrossAxisAlignment.start,
                                    //               mainAxisAlignment:
                                    //               MainAxisAlignment.start,
                                    //               children: [
                                    //                 Text('Bowler : ' +
                                    //                     liveS
                                    //                         .liveScore
                                    //                         .stats
                                    //                         .data
                                    //                         .bowling[1]
                                    //                         .scores[index]
                                    //                         .bowler
                                    //                         .toString()),
                                    //                 Row(
                                    //                   children: [
                                    //                     Text('Wickets : ' +
                                    //                         liveS
                                    //                             .liveScore
                                    //                             .stats
                                    //                             .data
                                    //                             .bowling[1]
                                    //                             .scores[index]
                                    //                             .w
                                    //                             .toString()),
                                    //                     SizedBox(
                                    //                       width: 12.0,
                                    //                     ),
                                    //                     Text('Runs : ' +
                                    //                         liveS
                                    //                             .liveScore
                                    //                             .stats
                                    //                             .data
                                    //                             .bowling[1]
                                    //                             .scores[index]
                                    //                             .r
                                    //                             .toString()),
                                    //                     SizedBox(
                                    //                       width: 12.0,
                                    //                     ),
                                    //                     Text('6\'s : ' +
                                    //                         liveS
                                    //                             .liveScore
                                    //                             .stats
                                    //                             .data
                                    //                             .bowling[1]
                                    //                             .scores[index]
                                    //                             .the6S
                                    //                             .toString()),
                                    //                     SizedBox(
                                    //                       width: 12.0,
                                    //                     ),
                                    //                     Text('4\'s : ' +
                                    //                         liveS
                                    //                             .liveScore
                                    //                             .stats
                                    //                             .data
                                    //                             .bowling[1]
                                    //                             .scores[index]
                                    //                             .the4S
                                    //                             .toString()),
                                    //                     SizedBox(
                                    //                       width: 12.0,
                                    //                     ),
                                    //                     Text('0\'s : ' +
                                    //                         liveS
                                    //                             .liveScore
                                    //                             .stats
                                    //                             .data
                                    //                             .bowling[1]
                                    //                             .scores[index]
                                    //                             .the0S
                                    //                             .toString()),
                                    //                   ],
                                    //                 ),
                                    //                 SizedBox(
                                    //                   height: 5.0,
                                    //                 ),
                                    //               ],
                                    //             );
                                    //           },
                                    //         ),
                                    //       ),
                                    //       SizedBox(
                                    //         height: 5.0,
                                    //       ),
                                    //     ],
                                    //   ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 10.0),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.only(top: 200.0),
                        child: Center(
                          child: Container(
                            child: SizedBox(
                              width: SizeConfig.blockSizeHorizontal * 40,
                              height: SizeConfig.blockSizeHorizontal * 40,
                              child: LiquidCircularProgressIndicator(
                                value: 0.40,
                                // Defaults to 0.5.
                                valueColor: AlwaysStoppedAnimation(
                                    Color.fromRGBO(212, 14, 81, 1)),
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
                                      width:
                                          SizeConfig.blockSizeHorizontal * 25,
                                    ),
                                    Text(
                                      "Loading...",
                                      style: TextStyle(
                                        fontSize:
                                            SizeConfig.blockSizeVertical * 3,
                                        color: Colors.grey[400],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
              },
            ),
          ],
        ),
      ),
    );
    // return Scaffold(body: StreamBuilder(
    //   stream: channel.stream,
    //   builder: (context,snapshot){
    //     return SelectableText(
    //       snapshot.data.toString()
    //     );
    //   },
    // ),);
  }
}
