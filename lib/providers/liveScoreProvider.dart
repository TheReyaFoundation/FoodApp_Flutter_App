import 'package:flutter/material.dart';
import 'package:cricview/models/liveScore.dart';

class LiveScoreProvider extends ChangeNotifier {
  LiveScore _liveScore;

  String _score1;
  String _score2;
  int _diff;
  int _diffWick;
  String _secondInningTeam; // team after 2nd inning

  LiveScore get liveScore => _liveScore;

  String get score1 => _score1;

  String get score2 => _score2;

  int get diff => _diff;

  int get diffWick => _diffWick;

  String get secondInningTeam => _secondInningTeam;

  void setLiveScore(LiveScore liveScoreData) {
    print('41 LiveScore');
    _liveScore = liveScoreData;
    print(_liveScore.stats.data.tossWinnerTeam);
    notifyListeners();
    if (_liveScore.score.score != null && _liveScore.score.team1 != null)
      _score1 = _liveScore.score.score
          .split('v')[0]
          .replaceAll(_liveScore.score.team1, '')
          .trim();
    if (_liveScore.score.score != null && _liveScore.score.team2 != null)
      _score2 = _liveScore.score.score
          .split('v')[1]
          .replaceAll(_liveScore.score.team2, '')
          .trim();
    // print('here1');print(_score1.isEmpty);
    // print('here2');print(_score2);
    if (_score1 != null &&
        _score2 != null &&
        _score1.isNotEmpty &&
        _score2.isNotEmpty) if (int.parse(_score1.split('/')[0])
            is int &&
        int.parse(_score2.split('/')[0]) is int)
      (int.parse(_score1.split('/')[0]) > int.parse(_score2.split('/')[0]))
          ? _diff = int.parse(_score1.split('/')[0]) -
              int.parse(_score2.split('/')[0])
          : _diff = int.parse(_score2.split('/')[0]) -
              int.parse(_score1.split('/')[0]);

    if (_liveScore.score.score != null && _score1.split('/').length>=2 &&
        (int.parse(_score1.split('/')[1].replaceAll('*', '').trim())
            is int)) if (_liveScore.score.score.split('v')[0].contains('*')) {
      _secondInningTeam =
          _liveScore.score.score.split('v')[0].trim().split(' ')[0].trim();
      _diffWick =
          10 - int.parse(_score1.split('/')[1].replaceAll('*', '').trim());
    } else {
      if (int.parse(_score2.split('/')[1].replaceAll('*', '').trim()) is int
      && _score2.split('/').length>=2) {
        _secondInningTeam =
            _liveScore.score.score.split('v')[1].trim().split(' ')[0].trim();
        _diffWick =
            10 - int.parse(_score2.split('/')[1].replaceAll('*', '').trim());
      }
    }
    // print(10 - int.parse(_score1.split('/')[1].replaceAll('*', '').trim()));
    // print(10 - int.parse(_score2.split('/')[1].replaceAll('*', '').trim()));
    // print('123456');

    // print(_liveScore.score.score.split('v')[0]);
    // print(_liveScore.score.score.split('v')[1]);
    // print('1000');
    // print(_liveScore.score.score.split('v')[0].trim().split(' ')[0]);
    // print(_liveScore.score.score.split('v')[1].trim().split(' ')[0]);
    // print('789');
    // print(liveScore.team1.contains(winningTeam));
    // print(liveScore.team2.contains(winningTeam));
    // print('123456 '+_secondInningTeam);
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
