import 'package:flutter/material.dart';
import 'package:cricview/models/liveScore.dart';

class LiveScoreProvider extends ChangeNotifier{

  LiveScore _liveScore;

  String _score1;
  String _score2;
  int _diff;

  LiveScore get liveScore => _liveScore;

  String get score1 => _score1;
  String get score2 => _score2;
  int get diff => _diff;

  void setLiveScore(LiveScore liveScoreData){
    print('41 LiveScore');print(liveScoreData);
    _liveScore = liveScoreData;
    notifyListeners();
    if(_liveScore.score.score!=null &&_liveScore
        .score
        .team1!=null)
      _score1 = _liveScore
        .score.score
        .split(
        'v')[0]
        .replaceAll(
        _liveScore
            .score
            .team1,
        '')
        .trim();
    if(_liveScore.score.score!=null &&_liveScore
        .score
        .team2!=null)_score2 = _liveScore
        .score.score
        .split(
        'v')[1]
        .replaceAll(
        _liveScore
            .score
            .team2,
        '')
        .trim();
    // print('here1');print(_score1.isEmpty);
    // print('here2');print(_score2);
    if(_score1!=null&&_score2!=null &&_score1.isNotEmpty&&_score2.isNotEmpty)
      if(int.parse(_score1.split('/')[0]) is int && int.parse(_score2.split('/')[0]) is int)
      (int.parse(_score1.split('/')[0]) > int.parse(
        _score2.split('/')[0])) ? _diff = int.parse(
        _score1.split('/')[0]) - int.parse(
        _score2.split('/')[0]) :_diff = int.parse(
        _score2.split('/')[0]) - int.parse(
        _score1.split('/')[0]);
    notifyListeners();
  }
}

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