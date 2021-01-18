// import 'package:better_player/better_player.dart';
// import 'package:flutter/material.dart';
//
// class VideoPlayerWidget extends StatefulWidget {
//
//   final String videoUrl;
//   VideoPlayerWidget({this.videoUrl});
//
//   @override
//   _VideoPlayerWidgetState createState() => _VideoPlayerWidgetState();
// }
//
// class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
//
//   // VideoPlayerController videoPlayerController;
//   // ChewieController chewieController;
//   // BetterPlayerController _betterPlayerController;
//
//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(12),
//       child: Container(
//         width: MediaQuery.of(context).size.width,
//         margin: EdgeInsets.symmetric(horizontal: 5.0),
//         decoration: BoxDecoration(
//           color: Colors.red,
//           borderRadius: BorderRadius.circular(8),
//         ),
//         child: AspectRatio(
//           aspectRatio: 16 / 9,
//           child: BetterPlayer(
//             controller: _betterPlayerController,
//           ),
//         )
//         // child: chewieController == null ? Center(
//         //   child: CircularProgressIndicator(),
//         // ) : Chewie(
//         //   controller: chewieController,
//         // )
//       ),
//     );
//   }
//
//   @override
//   void initState() {
//     super.initState();
//     // BetterPlayerDataSource betterPlayerDataSource = BetterPlayerDataSource(
//     //     BetterPlayerDataSourceType.network,
//     //     "https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4");
//     // _betterPlayerController = BetterPlayerController(
//     //     BetterPlayerConfiguration(),
//     //     betterPlayerDataSource: betterPlayerDataSource);
//   }
//
//   // @override
//   // void initState() {
//   //   super.initState();
//   //   // init();
//   // }
//   //
//   // void init()  async{
//   //   videoPlayerController = VideoPlayerController.network("${widget.videoUrl}");
//   //   await videoPlayerController.initialize();
//   //   setState(() {
//   //     chewieController = ChewieController(
//   //         videoPlayerController: videoPlayerController,
//   //         autoPlay: true,
//   //         looping: true,
//   //         autoInitialize: true,
//   //         aspectRatio: 16/9
//   //     );
//   //   });
//   // }
//
//   // @override
//   // void dispose() {
//   //   videoPlayerController.dispose();
//   //   chewieController.dispose();
//   //   super.dispose();
//   // }
//
// }
