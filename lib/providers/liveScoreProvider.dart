// import 'package:flutter/foundation.dart';
// import 'package:web_socket_channel/web_socket_channel.dart';
// import 'package:cricview/models/liveScore.dart';
//
// const serverUrl = 'wss://sdew5q3hgh.execute-api.ap-south-1.amazonaws.com/dev';
//
// class LiveScoreProvider extends ChangeNotifier {
//   LiveScoreProvider() {
//     fetchLiveScore();
//   }
//
//   LiveScore _liveScore;
//
//   LiveScore get liveScore => _liveScore;
//
//   fetchLiveScore() {
//     print('hurryyyyyyyyyyy');
//     _liveScore = null;
//     notifyListeners();
//     final WebSocketChannel channel = WebSocketChannel.connect(Uri.parse(serverUrl));
//     channel.stream.asBroadcastStream(onListen: (event) {
//       print('**************23');
//       print(event);
//       _liveScore = liveScoreFromJson(event.toString());
//     });
//     notifyListeners();
//     // _liveScore = liveScoreFromJson()
//   }
// }