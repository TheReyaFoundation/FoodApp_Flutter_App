import 'package:flutter/material.dart';

// import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/screens/cricview/CricviewHome/video_arguments_class.dart';
import 'package:cricview/utilities/size_config.dart';

// import 'package:cricview/providers/cricview_home_provider.dart';
// import 'package:cricview/models/cricview_new_video_model.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cricview/components/video_items.dart';

class AllVideoScreen extends StatefulWidget {
  static String id = "all_video_screen";
  final String title;

  AllVideoScreen({@required this.title});

  @override
  _AllVideoScreenState createState() => _AllVideoScreenState();
}

class _AllVideoScreenState extends State<AllVideoScreen> {
  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context).settings.arguments as VideoScreenArguments;

    SizeConfig().init(context);
    return Scaffold(
      backgroundColor: Colors.white,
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
                args.title,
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
        margin: EdgeInsets.symmetric(
            horizontal: SizeConfig.blockSizeHorizontal * 5),
        child: ListView.builder(
            itemCount: args.listOfVideos.length,
            itemBuilder: (context, itemPosition) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => VideoItems(
                        videoUrl: args.listOfVideos[itemPosition].mediaUrl,
                        caption: args.listOfVideos[itemPosition].caption,
                        igUrl: args.listOfVideos[itemPosition].permalink,
                        looping: true,
                        key: Key(args.listOfVideos[itemPosition].thumbnailUrl),
                        autoplay: true,
                      ),
                    ),
                  );
                },
                child: Container(
                  margin: EdgeInsets.symmetric(
                      vertical: SizeConfig.blockSizeVertical * 1),
                  height: SizeConfig.blockSizeHorizontal * 25,
                  decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey[200]),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(10),
                            bottomLeft: Radius.circular(10)),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(10),
                                bottomLeft: Radius.circular(10)),
                            color: Colors.black,
                          ),
                          width: SizeConfig.blockSizeHorizontal * 25,
                          height: SizeConfig.blockSizeHorizontal * 25,
                          child: Stack(
                            children: [
                              CachedNetworkImage(
                                fit: BoxFit.fitHeight,
                                width: SizeConfig.blockSizeHorizontal * 25,
                                height: SizeConfig.blockSizeHorizontal * 25,
                                imageUrl: args
                                    .listOfVideos[itemPosition].thumbnailUrl,
                              ),
                              Center(
                                child: Icon(
                                  Icons.play_circle_outline_rounded,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          margin: EdgeInsets.symmetric(
                            vertical: SizeConfig.blockSizeVertical * 1,
                            horizontal: SizeConfig.blockSizeHorizontal * 2,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                args.listOfVideos[itemPosition].caption,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Spacer(),
                              Expanded(
                                child: Text(
                                  "${args.listOfVideos[itemPosition].timestamp.toString().substring(11, 16)} | ${args.listOfVideos[itemPosition].timestamp.toString().substring(0, 10)}",
                                  style: TextStyle(color: Colors.black),
                                ),
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            }),
      ),
    );
  }
}
