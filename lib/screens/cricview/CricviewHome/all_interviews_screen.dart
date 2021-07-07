import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cricview/providers/cricview_home_provider.dart';
import 'package:provider/provider.dart';
import 'package:cricview/screens/cricview/CricviewHome/components/youtube_video_screen.dart';
import 'package:cricview/models/youtube_video_model.dart';
import 'package:intl/intl.dart';

class AllInterviewScreen extends StatefulWidget {
  final String title;

  const AllInterviewScreen({Key key, this.title}) : super(key: key);

  @override
  _AllInterviewScreenState createState() => _AllInterviewScreenState();
}

class _AllInterviewScreenState extends State<AllInterviewScreen> {
  List<YoutubeVideos> allData = [];

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    final cricViewHomeProvider =
        Provider.of<CricviewHomeProvider>(context, listen: false);
    (widget.title == 'All Interviews')
        ? allData = cricViewHomeProvider.getYoutubeVideosList
        : allData = cricViewHomeProvider.getYoutubePopularVideos;
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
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
                widget.title,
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
            itemCount: allData.length,
            itemBuilder: (context, itemPosition) {
              YoutubeVideos _youtubeVideo = allData[itemPosition];
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => YouTubeVideoScreen(
                        key: Key("AllInterview" + _youtubeVideo.id),
                        youtubeVideos: _youtubeVideo,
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
                                imageUrl: _youtubeVideo.thumbnails,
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
                                _youtubeVideo.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Spacer(),
                              Expanded(
                                child: Text(
                                  "Uploaded Date: " +
                                      DateFormat("yyyy-MM-dd")
                                          .format(_youtubeVideo.uploadedDate),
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
