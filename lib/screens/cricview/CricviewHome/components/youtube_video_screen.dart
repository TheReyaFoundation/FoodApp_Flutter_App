import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cricview/models/youtube_video_model.dart';
import 'package:intl/intl.dart';

class YouTubeVideoScreen extends StatefulWidget {
  final YoutubeVideos youtubeVideos;

  const YouTubeVideoScreen({Key key, this.youtubeVideos}) : super(key: key);

  @override
  _YouTubeVideoScreenState createState() => _YouTubeVideoScreenState();
}

class _YouTubeVideoScreenState extends State<YouTubeVideoScreen> {
  bool _isLoading = true;
  YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: widget.youtubeVideos.id,
      flags: YoutubePlayerFlags(
        hideControls: false,
        // controlsVisibleAtStart: true,
        loop: true,
        autoPlay: true,
        mute: false,
      ),
    );
    setState(() {
      _isLoading = false;
    });
  }

  // getIdFromVideo(String videoUrl) {
  //   String videoID = YoutubePlayer.convertUrlToId(videoUrl);
  //   _controller = YoutubePlayerController(
  //     initialVideoId: YoutubePlayer.convertUrlToId(videoUrl),
  //     flags: YoutubePlayerFlags(
  //       hideControls: false,
  //       controlsVisibleAtStart: true,
  //       loop: true,
  //       autoPlay: true,
  //       mute: false,
  //     ),
  //   );
  //   setState(() {
  //     _isLoading = false;
  //   });
  // }

  @override
  void deactivate() {
    _controller.pause();
    super.deactivate();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _launchInBrowser(String url) async {
    if (await canLaunch(url)) {
      await launch(url, forceSafariVC: false, forceWebView: false);
    } else {
      print('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return _isLoading
        ? Center(
            child: CircularProgressIndicator(),
          )
        : YoutubePlayerBuilder(
            key: Key(widget.youtubeVideos.playlistId),
            player: YoutubePlayer(
                showVideoProgressIndicator: true,
                key: Key(widget.youtubeVideos.id),
                // bottomActions: [
                //   CurrentPosition(),
                //   const SizedBox(width: 10.0),
                //   ProgressBar(isExpanded: true),
                //   const SizedBox(width: 10.0),
                //   RemainingDuration(),
                //   FullScreenButton(),
                // ],
                controller: _controller),
            builder: (context, player) {
              return Scaffold(
                backgroundColor: Colors.white,
                appBar: AppBar(
                  elevation: 0.0,
                  title: Text(
                    widget.youtubeVideos.title,
                    style: TextStyle(color: Colors.black),
                  ),
                  leading: IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: Colors.black,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  automaticallyImplyLeading: true,
                  backgroundColor: Colors.white,
                  actions: [
                    Padding(
                      padding: const EdgeInsets.only(right: 5.0),
                      child: Center(
                        child: GestureDetector(
                          onTap: () {
                            _launchInBrowser(
                                'https://youtu.be/${widget.youtubeVideos.id}');
                          },
                          child: Image.asset(
                            "assets/icons/youtube.png",
                            height: 40.0,
                            width: 40.0,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                body: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // some widgets
                      player,
                      SizedBox(
                        height: 10.0,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text("Uploaded Date: " +
                                DateFormat("yyyy-MM-dd")
                                    .format(widget.youtubeVideos.uploadedDate)),
                            SizedBox(
                              height: 10.0,
                            ),
                            Text(widget.youtubeVideos.description),
                          ],
                        ),
                      ),

                      //some other widgets
                    ],
                  ),
                ),
              );
            },
          );
  }
}
