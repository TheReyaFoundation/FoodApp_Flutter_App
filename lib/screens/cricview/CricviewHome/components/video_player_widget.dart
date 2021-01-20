
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:foodapp_master/utilities/size_config.dart';

class VideoPlayerWidget extends StatefulWidget {

  final String videoUrl;
  VideoPlayerWidget({this.videoUrl});

  @override
  _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {

  VideoPlayerController videoPlayerController;
  ChewieController chewieController;

  @override
  Widget build(BuildContext context) {
    return videoPlayerController.value.initialized ? AspectRatio(
      aspectRatio: videoPlayerController.value.aspectRatio,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Chewie(
          controller: chewieController,
        ),
      ),
    ) :
    Container(
      margin: EdgeInsets.symmetric(horizontal: 10),
      child: Center(
        child: SizedBox(
          width: 20,
            height: 20,
            child: CircularProgressIndicator()
        ),
      ),
      width: SizeConfig.blockSizeHorizontal * 70,
      decoration: BoxDecoration(
        color: Colors.grey[300],
        borderRadius: BorderRadius.circular(7)
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    print("init");
    videoPlayerController = VideoPlayerController.network(
      "${widget.videoUrl}"
    )
      ..initialize().then((_) {
        // Ensure the first frame is shown after the video is initialized, even before the play button has been pressed.
        chewieController = ChewieController(
          videoPlayerController: videoPlayerController
        );
        setState(() {});
      });
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if(!videoPlayerController.value.initialized){
      videoPlayerController = VideoPlayerController.network(
          "${widget.videoUrl}"
      )
        ..initialize().then((_) {
          // Ensure the first frame is shown after the video is initialized, even before the play button has been pressed.
          chewieController = ChewieController(
              videoPlayerController: videoPlayerController
          );
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    videoPlayerController.dispose();
    chewieController.dispose();
    super.dispose();
  }
}
