import 'package:cricview/utilities/size_config.dart';
import 'package:flutter/material.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:cricview/models/liveScore.dart';
import 'package:cricview/providers/liveScoreProvider.dart';
import 'package:provider/provider.dart';

class LiveGames extends StatefulWidget {
  @override
  _LiveGamesState createState() => _LiveGamesState();
}

const serverUrl = 'wss://sdew5q3hgh.execute-api.ap-south-1.amazonaws.com/dev';

class _LiveGamesState extends State<LiveGames> {
  final WebSocketChannel channel =
      WebSocketChannel.connect(Uri.parse(serverUrl));

  @override
  void dispose() {
    channel.sink.close(); //status.goingAway
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // final liveS = Provider.of<LiveScoreProvider>(context);
    // print('=========30');
    // (liveS!=null)?print("yes"):print('no');
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            StreamBuilder(
              stream: channel.stream,
              builder: (context, snapshot) {
                LiveScore liveScore;
                (snapshot.hasData)
                    ? liveScore = liveScoreFromJson(snapshot.data.toString())
                    : liveScore = null;
                print(liveScore);
                return snapshot.hasData
                    ? Padding(
                        padding: const EdgeInsets.all(10.0),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              color: Colors.white,
                              height: SizeConfig.blockSizeVertical * 28,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: SizeConfig.blockSizeVertical * 20,
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.only(
                                              topRight: Radius.circular(12),
                                              topLeft: Radius.circular(12))),
                                      child: Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    liveScore.score.team1,
                                                    style: TextStyle(
                                                        color: Colors.black),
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
                                                        radius: 45,
                                                      ),
                                                      SizedBox(
                                                        width: SizeConfig
                                                                .blockSizeHorizontal *
                                                            2,
                                                      ),
                                                      Column(children: [
                                                        Text(
                                                          liveScore.score.score
                                                              .split('v')[0]
                                                              .replaceAll(
                                                                  liveScore
                                                                      .score
                                                                      .team1,
                                                                  '')
                                                              .trim(),
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontSize: SizeConfig
                                                                      .blockSizeVertical *
                                                                  2.7),
                                                        ),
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
                                            Container(
                                              width: 1,
                                              height:
                                                  SizeConfig.blockSizeVertical *
                                                      10,
                                              color: Colors.grey,
                                            ),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  liveScore.score.team2,
                                                  style: TextStyle(
                                                      color: Colors.black),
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
                                                      Text(
                                                        liveScore.score.score
                                                            .split('v')[1]
                                                            .replaceAll(
                                                                liveScore.score
                                                                    .team2,
                                                                '')
                                                            .trim(),
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontSize: SizeConfig
                                                                    .blockSizeVertical *
                                                                2.7),
                                                      ),
                                                      // Text(
                                                      //   "(34.1)",
                                                      //   style: TextStyle(
                                                      //       // fontSize: SizeConfig.blockSizeVertical * 2.7
                                                      //       ),
                                                      // )
                                                    ]),
                                                    SizedBox(
                                                      width: SizeConfig
                                                              .blockSizeHorizontal *
                                                          2,
                                                    ),
                                                    CircleAvatar(
                                                      radius: 45,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    // Container(
                                    //   // margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                                    //   padding: EdgeInsets.symmetric(
                                    //       horizontal:
                                    //           SizeConfig.blockSizeHorizontal *
                                    //               5),
                                    //   height: SizeConfig.blockSizeVertical * 5,
                                    //   decoration: BoxDecoration(
                                    //       color: Colors.grey[200],
                                    //       borderRadius: BorderRadius.only(
                                    //           bottomRight: Radius.circular(12),
                                    //           bottomLeft: Radius.circular(12))),
                                    //   child: Row(
                                    //     mainAxisAlignment:
                                    //         MainAxisAlignment.spaceEvenly,
                                    //     children: [
                                    //       CircleAvatar(
                                    //         radius:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 2,
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //       Container(
                                    //         height:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         width:
                                    //             SizeConfig.blockSizeVertical *
                                    //                 4,
                                    //         decoration: BoxDecoration(
                                    //           // borderRadius: BorderRadius.circular(50),
                                    //           shape: BoxShape.circle,
                                    //           border: Border.all(
                                    //               color: Colors.pink, width: 3),
                                    //         ),
                                    //         child: Center(
                                    //           child: Text("1"),
                                    //         ),
                                    //       ),
                                    //     ],
                                    //   ),
                                    // )
                                  ],
                                ),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left:15.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  if(liveScore.score.score!=null)Text(
                                    liveScore.score.score,
                                    style: TextStyle(color: Colors.black),
                                  ),
                                  if(liveScore.state.data.tossWinnerTeam!=null)Text(
                                      'Toss Winner Team : ' +
                                          liveScore.state.data.tossWinnerTeam
                                              .toString(),
                                      style: TextStyle(color: Colors.black)),
                                  if(liveScore.state.data.manOfTheMatch.name!=null)Text(
                                      'Man Of The Match : ' +
                                          liveScore.state.data.manOfTheMatch.name
                                              .toString(),
                                      style: TextStyle(color: Colors.black)),
                                  if(liveScore.state.data.winnerTeam!=null)Text(
                                      'Winner Team : ' +
                                          liveScore.state.data.winnerTeam
                                              .toString(),
                                      style: TextStyle(color: Colors.black)),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 5.0,
                            ),
                            Divider(),

                            //team info
                            if(liveScore.state.data.team[0]!=null)ExpansionTile(
                              title: Text(
                                  liveScore.state.data.team[0].name.toString() +
                                      '\'s Team:',
                                  style: TextStyle(fontSize: 18)),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.team[0].players.length,
                                    itemBuilder: (context, index) {
                                      return Text(liveScore
                                          .state.data.team[0].players[index].name
                                          .toString());
                                    },
                                  ),
                                ),
                                SizedBox(
                                  height: 5.0,
                                ),
                              ],
                            ),
                            if(liveScore.state.data.team[0]!=null)Divider(),
                            if(liveScore.state.data.team[1]!=null)ExpansionTile(
                              title: Text(
                                  liveScore.state.data.team[1].name.toString() +
                                      '\'s Team:',
                                  style: TextStyle(fontSize: 18)),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.team[1].players.length,
                                    itemBuilder: (context, index) {
                                      return Text(liveScore
                                          .state.data.team[1].players[index].name
                                          .toString());
                                    },
                                  ),
                                ),
                                SizedBox(
                                  height: 5.0,
                                ),
                              ],
                            ),
                            if(liveScore.state.data.team[1]!=null)Divider(),

                            //batting
                            if(liveScore.state.data.batting[0]!=null)ExpansionTile(
                              title: Text(
                                liveScore.state.data.batting[0].title
                                    .toString(),
                                style: TextStyle(fontSize: 18),
                              ),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.batting[0].scores.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text('Batsman : ' +
                                              liveScore.state.data.batting[0]
                                                  .scores[index].batsman
                                                  .toString()),
                                          Text('Dismissal : ' +
                                              liveScore.state.data.batting[0]
                                                  .scores[index].dismissal
                                                  .toString()),
                                          Text('Dismissal Info : ' +
                                              liveScore.state.data.batting[0]
                                                  .scores[index].dismissalInfo
                                                  .toString()),
                                          SizedBox(
                                            height: 5.0,
                                          ),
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
                            if(liveScore.state.data.batting[0]!=null)Divider(),
                            if(liveScore.state.data.batting[1]!=null)ExpansionTile(
                              title: Text(
                                liveScore.state.data.batting[1].title
                                    .toString(),
                                style: TextStyle(fontSize: 18),
                              ),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.batting[1].scores.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text('Batsman : ' +
                                              liveScore.state.data.batting[1]
                                                  .scores[index].batsman
                                                  .toString()),
                                          Text('Dismissal : ' +
                                              liveScore.state.data.batting[1]
                                                  .scores[index].dismissal
                                                  .toString()),
                                          Text('Dismissal Info : ' +
                                              liveScore.state.data.batting[1]
                                                  .scores[index].dismissalInfo
                                                  .toString()),
                                          SizedBox(
                                            height: 5.0,
                                          ),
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
                            if(liveScore.state.data.batting[1]!=null)Divider(),

                            //bowling
                            if(liveScore.state.data.bowling[0]!=null)ExpansionTile(
                              title: Text(
                                liveScore.state.data.bowling[0].title
                                    .toString(),
                                style: TextStyle(fontSize: 18),
                              ),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.bowling[0].scores.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text('Bowler : ' +
                                              liveScore.state.data.bowling[0]
                                                  .scores[index].bowler
                                                  .toString()),
                                          Row(
                                            children: [
                                              Text('Wickets : ' +
                                                  liveScore.state.data.bowling[0]
                                                      .scores[index].w
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('Runs : ' +
                                                  liveScore.state.data.bowling[0]
                                                      .scores[index].r
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('6\'s : ' +
                                                  liveScore.state.data.bowling[0]
                                                      .scores[index].the6S
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('4\'s : ' +
                                                  liveScore.state.data.bowling[0]
                                                      .scores[index].the4S
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('0\'s : ' +
                                                  liveScore.state.data.bowling[0]
                                                      .scores[index].the0S
                                                      .toString()),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 5.0,
                                          ),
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
                            if(liveScore.state.data.bowling[0]!=null)Divider(),
                            if(liveScore.state.data.bowling[1]!=null)ExpansionTile(
                              title: Text(
                                  liveScore.state.data.bowling[1].title
                                      .toString(),
                                  style: TextStyle(fontSize: 18)),
                              children: [
                                SizedBox(
                                  height: 5.0,
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left:15.0),
                                  child: ListView.builder(
                                    physics: NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: liveScore
                                        .state.data.bowling[1].scores.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Text('Bowler : ' +
                                              liveScore.state.data.bowling[1]
                                                  .scores[index].bowler
                                                  .toString()),
                                          Row(
                                            children: [
                                              Text('Wickets : ' +
                                                  liveScore.state.data.bowling[1]
                                                      .scores[index].w
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('Runs : ' +
                                                  liveScore.state.data.bowling[1]
                                                      .scores[index].r
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('6\'s : ' +
                                                  liveScore.state.data.bowling[1]
                                                      .scores[index].the6S
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('4\'s : ' +
                                                  liveScore.state.data.bowling[1]
                                                      .scores[index].the4S
                                                      .toString()),
                                              SizedBox(
                                                width: 12.0,
                                              ),
                                              Text('0\'s : ' +
                                                  liveScore.state.data.bowling[1]
                                                      .scores[index].the0S
                                                      .toString()),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 5.0,
                                          ),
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
                            if(liveScore.state.data.bowling[1]!=null)Divider(),
                          ],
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
  }
}
