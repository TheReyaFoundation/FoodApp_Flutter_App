// import 'package:better_player/better_player.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/api_handler.dart';
import 'package:foodapp_master/models/cric_view_home_model.dart';
import 'package:foodapp_master/models/circ_view_home_model_news_post.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/components/news_card.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/components/video_player_widget.dart';
import 'package:foodapp_master/screens/cricview/CricviewHome/all_news_screen.dart';
import 'package:video_player/video_player.dart';

class CricViewHomeIndex extends StatefulWidget {
  @override
  _CricViewHomeIndexState createState() => _CricViewHomeIndexState();
}

class _CricViewHomeIndexState extends State<CricViewHomeIndex> {

  bool isLoading = true;
  CricViewHomeModel data;
  List<CircViewHomeModelNewsPost> listOfLatestNews = [];
  List<CircViewHomeModelNewsPost> listOfAllNews = [];
  List<LatestVideos> listOfVideos;
  // BetterPlayerController _betterPlayerController;
  VideoPlayerController _controller;
  ChewieController chewieController;


  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    // List<Data> listOfData = data.data;
    // List<LatestCricview> listOfLatestPosts = listOfData.first.latestPosts;

    

    return ModalProgressHUD(
      inAsyncCall: isLoading,
      child: SingleChildScrollView(
        child: Container(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: Theme.of(context).primaryColor,
                height: SizeConfig.blockSizeVertical * 30,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        height:SizeConfig.blockSizeVertical * 20,
                        margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                            borderRadius: BorderRadius.only(topRight: Radius.circular(12),topLeft: Radius.circular(12))
                        ),
                        child: Center(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [

                              Container(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("India",style: TextStyle(
                                        color: Colors.black
                                    ),),
                                    SizedBox(height: SizeConfig.blockSizeVertical * 1,),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        CircleAvatar(
                                          radius: 45,
                                        ),
                                        SizedBox(width: SizeConfig.blockSizeHorizontal * 2,),
                                        Column(
                                          children : [
                                            Text("126/5",style: TextStyle(
                                              color: Colors.black,
                                              fontSize: SizeConfig.blockSizeVertical * 2.7
                                            ),),
                                            Text("(34.1)",style: TextStyle(
                                                // fontSize: SizeConfig.blockSizeVertical * 2.7
                                            ),)
                                          ]
                                        )
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              Container(
                                width: 1,
                                height: SizeConfig.blockSizeVertical * 10,
                                color: Colors.grey,
                              ),

                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text("Australia",style: TextStyle(
                                      color: Colors.black
                                  ),),
                                  SizedBox(height: SizeConfig.blockSizeVertical * 1,),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Column(
                                          children : [
                                            Text("126/5",style: TextStyle(
                                                color: Colors.black,
                                                fontSize: SizeConfig.blockSizeVertical * 2.7
                                            ),),
                                            Text("(34.1)",style: TextStyle(
                                              // fontSize: SizeConfig.blockSizeVertical * 2.7
                                            ),)
                                          ]
                                      ),
                                      SizedBox(width: SizeConfig.blockSizeHorizontal * 2,),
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
                      Container(
                        margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                        padding: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                        height: SizeConfig.blockSizeVertical * 5,
                        decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.only(bottomRight: Radius.circular(12),bottomLeft: Radius.circular(12))
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            CircleAvatar(
                              radius: SizeConfig.blockSizeVertical * 2,
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                            Container(
                              height: SizeConfig.blockSizeVertical * 4,
                              width: SizeConfig.blockSizeVertical * 4,
                              decoration: BoxDecoration(
                                // borderRadius: BorderRadius.circular(50),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.pink,width: 3),
                              ),
                              child: Center(
                                child: Text("1"),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),

              SizedBox(height: SizeConfig.blockSizeVertical * 2,),

              Container(
                margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("NEWS",
                      style: TextStyle(
                          color: Colors.black,
                          fontSize: SizeConfig.blockSizeVertical * 3
                      ),),
                    Text("Get all your updates here",
                      style: TextStyle(
                          // color: Colors.black,
                          fontSize: SizeConfig.blockSizeVertical * 2
                      ),),

                    ...listOfLatestNews.map<Widget>((post){
                      return NewsCard(latestPost : post);
                    }),


                    FlatButton(
                      onPressed: () {
                        Navigator.pushNamed(context, AllNewsScreen.id,arguments: listOfAllNews);
                      },
                      child: Row(
                        children: [
                          Text("View More",style: TextStyle(
                            color: Theme.of(context).primaryColor
                          ),),
                          SizedBox(width: 10,),
                          Icon(Icons.arrow_forward,color: Theme.of(context).primaryColor)
                        ],
                      ),

                    )

                  ],
                ),
              ),

              SizedBox(height: SizeConfig.blockSizeVertical * 2,),

              Container(
                margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
                child: Text("Featured Videos",
                  style: TextStyle(
                      color: Colors.black,
                      fontSize: SizeConfig.blockSizeVertical * 3
                  ),),
              ),
              Container(
                margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
                child: Text("Watch all of your favorite videos",
                  style: TextStyle(
                      // color: Colors.grey,
                      fontSize: SizeConfig.blockSizeVertical * 2
                  ),),
              ),


              // Container(
              //   margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 2,),
              //   child: CarouselSlider(
              //     options: CarouselOptions(
              //       height: 200.0,
              //       aspectRatio: 16/9,
              //       viewportFraction: 0.8,
              //       initialPage: 0,
              //       autoPlayCurve: Curves.fastOutSlowIn,
              //       enlargeCenterPage: true,
              //     ),
              //     items: [1,2,3,4,5].map((i) {
              //       return Builder(
              //         builder: (BuildContext context) {
              //           return
              //         },
              //       );
              //     }).toList(),
              //   ),
              // ),

              _controller.value.initialized
                  ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: Chewie(
                  controller: chewieController,
                ),
              )
                  : Container(),



          RaisedButton(
            onPressed: () {
              _controller.play();
            },

          ),

          // VideoPlayerWidget(videoUrl: "https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4",),

              Container(
                margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
                height: SizeConfig.blockSizeVertical * 23,
                width: SizeConfig.screenWidth,
                color: Colors.white,
                child: Image.asset("assets/images/ad1.PNG")
              ),

              Container(
                  margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
                  height: SizeConfig.blockSizeVertical * 23,
                  width: SizeConfig.screenWidth,
                  color: Colors.white,
                  child: Image.asset("assets/images/ad2.PNG")
              ),

              Container(
                  margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
                  height: SizeConfig.blockSizeVertical * 23,
                  width: SizeConfig.screenWidth,
                  color: Colors.white,
                  child: Image.asset("assets/images/ad3.PNG")
              ),


            ],
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    init();
  }

  void init() async{

    _controller = VideoPlayerController.network(
        'https://flutter.github.io/assets-for-api-docs/assets/videos/butterfly.mp4')
      ..initialize().then((_) {
        // Ensure the first frame is shown after the video is initialized, even before the play button has been pressed.
        chewieController = ChewieController(
          videoPlayerController: _controller,
          autoPlay: true,
          looping: true,
        );
        setState(() {});
      });

    var response = await CricViewHomeApiHandler.getLListOfAllNewsAndVideos();
    if(response !=null){
      response["data"][2]["latestCricview"].forEach((e){
        listOfLatestNews.add(CircViewHomeModelNewsPost.fromJson(e));
      });

      response["data"][2]["cricviewCrawler"].forEach((e){
        listOfAllNews.add(CircViewHomeModelNewsPost.fromJson(e));
      });

      data = CricViewHomeModel.fromJson(response);
      // data.data.first
      listOfVideos = data.data.first.latestVideos;
      setState(() {
        isLoading = false;
      });
    }
  }

}
