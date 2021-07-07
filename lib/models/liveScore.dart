// // To parse this JSON data, do
// //
// //     final liveScore = liveScoreFromJson(jsonString);
//
// import 'dart:convert';
//
// LiveScore liveScoreFromJson(String str) => LiveScore.fromJson(json.decode(json.decode(str)));
//
// String liveScoreToJson(LiveScore data) => json.encode(data.toJson());
//
// class LiveScore {
//   LiveScore({
//     this.matchId,
//     this.stats,
//     this.team2Image,
//     this.team2,
//     this.matchStarted,
//     this.team1,
//     this.matchDate,
//     this.score,
//     this.name,
//     this.team1Image,
//   });
//
//   String matchId;
//   Stats stats;
//   String team2Image;
//   String team2;
//   bool matchStarted;
//   String team1;
//   String matchDate;
//   LiveScoreScore score;
//   String name;
//   String team1Image;
//
//   factory LiveScore.fromJson(Map<String, dynamic> json) => LiveScore(
//     matchId: json["matchId"],
//     stats: Stats.fromJson(json["stats"]),
//     team2Image: json["team-2-image"],
//     team2: json["team-2"],
//     matchStarted: json["matchStarted"],
//     team1: json["team-1"],
//     matchDate: json["matchDate"],
//     score: LiveScoreScore.fromJson(json["score"]),
//     name: json["name"],
//     team1Image: json["team-1-image"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "matchId": matchId,
//     "stats": stats.toJson(),
//     "team-2-image": team2Image,
//     "team-2": team2,
//     "matchStarted": matchStarted,
//     "team-1": team1,
//     "matchDate": matchDate,
//     "score": score.toJson(),
//     "name": name,
//     "team-1-image": team1Image,
//   };
// }
//
// class LiveScoreScore {
//   LiveScoreScore({
//     this.stat,
//     this.score,
//     this.description,
//     this.matchStarted,
//     this.team1,
//     this.team2,
//     this.v,
//     this.ttl,
//     this.providerData,
//     this.creditsLeft,
//   });
//
//   String stat;
//   String score;
//   String description;
//   bool matchStarted;
//   String team1;
//   String team2;
//   String v;
//   int ttl;
//   ProviderData providerData;
//   int creditsLeft;
//
//   factory LiveScoreScore.fromJson(Map<String, dynamic> json) => LiveScoreScore(
//     stat: json["stat"],
//     score: json["score"],
//     description: json["description"],
//     matchStarted: json["matchStarted"],
//     team1: json["team-1"],
//     team2: json["team-2"],
//     v: json["v"],
//     ttl: json["ttl"],
//     providerData: ProviderData.fromJson(json["provider"]),
//     creditsLeft: json["creditsLeft"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "stat": stat,
//     "score": score,
//     "description": description,
//     "matchStarted": matchStarted,
//     "team-1": team1,
//     "team-2": team2,
//     "v": v,
//     "ttl": ttl,
//     "provider": providerData.toJson(),
//     "creditsLeft": creditsLeft,
//   };
// }
//
// class ProviderData {
//   ProviderData({
//     this.source,
//     this.url,
//     this.pubDate,
//   });
//
//   String source;
//   String url;
//   DateTime pubDate;
//
//   factory ProviderData.fromJson(Map<String, dynamic> json) => ProviderData(
//     source: json["source"],
//     url: json["url"],
//     pubDate: DateTime.parse(json["pubDate"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "source": source,
//     "url": url,
//     "pubDate": pubDate.toIso8601String(),
//   };
// }
//
// class Stats {
//   Stats({
//     this.dateTimeGmt,
//     this.data,
//     this.cache3,
//     this.creditsLeft,
//     this.v,
//     this.ttl,
//     this.provider,
//   });
//
//   DateTime dateTimeGmt;
//   Data data;
//   bool cache3;
//   int creditsLeft;
//   String v;
//   int ttl;
//   ProviderData provider;
//
//   factory Stats.fromJson(Map<String, dynamic> json) => Stats(
//     dateTimeGmt: DateTime.parse(json["dateTimeGMT"]),
//     data: Data.fromJson(json["data"]),
//     cache3: json["cache3"],
//     creditsLeft: json["creditsLeft"],
//     v: json["v"],
//     ttl: json["ttl"],
//     provider: ProviderData.fromJson(json["provider"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "dateTimeGMT": dateTimeGmt.toIso8601String(),
//     "data": data.toJson(),
//     "cache3": cache3,
//     "creditsLeft": creditsLeft,
//     "v": v,
//     "ttl": ttl,
//     "provider": provider.toJson(),
//   };
// }
//
// class Data {
//   Data({
//     this.fielding,
//     this.bowling,
//     this.batting,
//     this.team,
//     this.manOfTheMatch,
//     this.tossWinnerTeam,
//     this.winnerTeam,
//     this.matchStarted,
//   });
//
//   List<Fielding> fielding;
//   List<Bowling> bowling;
//   List<Batting> batting;
//   List<Team> team;
//   ManOfTheMatch manOfTheMatch;
//   String tossWinnerTeam;
//   String winnerTeam;
//   bool matchStarted;
//
//   factory Data.fromJson(Map<String, dynamic> json) => Data(
//     fielding: List<Fielding>.from(json["fielding"].map((x) => Fielding.fromJson(x))),
//     bowling: List<Bowling>.from(json["bowling"].map((x) => Bowling.fromJson(x))),
//     batting: List<Batting>.from(json["batting"].map((x) => Batting.fromJson(x))),
//     team: List<Team>.from(json["team"].map((x) => Team.fromJson(x))),
//     manOfTheMatch: json["man-of-the-match"]!=''?ManOfTheMatch.fromJson(json["man-of-the-match"]):null,
//     tossWinnerTeam: json["toss_winner_team"],
//     winnerTeam: json["winner_team"],
//     matchStarted: json["matchStarted"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "fielding": List<dynamic>.from(fielding.map((x) => x.toJson())),
//     "bowling": List<dynamic>.from(bowling.map((x) => x.toJson())),
//     "batting": List<dynamic>.from(batting.map((x) => x.toJson())),
//     "team": List<dynamic>.from(team.map((x) => x.toJson())),
//     "man-of-the-match": manOfTheMatch.toJson(),
//     "toss_winner_team": tossWinnerTeam,
//     "winner_team": winnerTeam,
//     "matchStarted": matchStarted,
//   };
// }
//
// class Batting {
//   Batting({
//     this.scores,
//     this.title,
//   });
//
//   List<BattingScore> scores;
//   String title;
//
//   factory Batting.fromJson(Map<String, dynamic> json) => Batting(
//     scores: List<BattingScore>.from(json["scores"].map((x) => BattingScore.fromJson(x))),
//     title: json["title"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
//     "title": title,
//   };
// }
//
// class BattingScore {
//   BattingScore({
//     this.dismissalBy,
//     this.dismissal,
//     this.sr,
//     this.the6S,
//     this.the4S,
//     this.m,
//     this.b,
//     this.r,
//     this.dismissalInfo,
//     this.batsman,
//     this.pid,
//   });
//
//   ManOfTheMatch dismissalBy;
//   String dismissal;
//   int sr;
//   int the6S;
//   int the4S;
//   int m;
//   int b;
//   int r;
//   String dismissalInfo;
//   String batsman;
//   String pid;
//
//   factory BattingScore.fromJson(Map<String, dynamic> json) => BattingScore(
//     dismissalBy: json["dismissal-by"] == null ? null : ManOfTheMatch.fromJson(json["dismissal-by"]),
//     dismissal: json["dismissal"],
//     sr: json["SR"],
//     the6S: json["6s"],
//     the4S: json["4s"],
//     m: json["M"],
//     b: json["B"],
//     r: json["R"],
//     dismissalInfo: json["dismissal-info"],
//     batsman: json["batsman"],
//     pid: json["pid"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "dismissal-by": dismissalBy == null ? null : dismissalBy.toJson(),
//     "dismissal": dismissal,
//     "SR": sr,
//     "6s": the6S,
//     "4s": the4S,
//     "M": m,
//     "B": b,
//     "R": r,
//     "dismissal-info": dismissalInfo,
//     "batsman": batsman,
//     "pid": pid,
//   };
// }
//
// class ManOfTheMatch {
//   ManOfTheMatch({
//     this.name,
//     this.pid,
//   });
//
//   String name;
//   String pid;
//
//   factory ManOfTheMatch.fromJson(Map<String, dynamic> json) => ManOfTheMatch(
//     name: json["name"],
//     pid: json["pid"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "name": name,
//     "pid": pid,
//   };
// }
//
// class Bowling {
//   Bowling({
//     this.scores,
//     this.title,
//   });
//
//   List<BowlingScore> scores;
//   String title;
//
//   factory Bowling.fromJson(Map<String, dynamic> json) => Bowling(
//     scores: List<BowlingScore>.from(json["scores"].map((x) => BowlingScore.fromJson(x))),
//     title: json["title"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
//     "title": title,
//   };
// }
//
// class BowlingScore {
//   BowlingScore({
//     this.nb,
//     this.wd,
//     this.the6S,
//     this.the4S,
//     this.the0S,
//     this.econ,
//     this.w,
//     this.r,
//     this.m,
//     this.o,
//     this.bowler,
//     this.pid,
//   });
//
//   String nb;
//   String wd;
//   int the6S;
//   int the4S;
//   int the0S;
//   String econ;
//   String w;
//   String r;
//   String m;
//   String o;
//   String bowler;
//   String pid;
//
//   factory BowlingScore.fromJson(Map<String, dynamic> json) => BowlingScore(
//     nb: json["NB"],
//     wd: json["WD"],
//     the6S: json["6s"],
//     the4S: json["4s"],
//     the0S: json["0s"],
//     econ: json["Econ"],
//     w: json["W"],
//     r: json["R"],
//     m: json["M"],
//     o: json["O"],
//     bowler: json["bowler"],
//     pid: json["pid"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "NB": nb,
//     "WD": wd,
//     "6s": the6S,
//     "4s": the4S,
//     "0s": the0S,
//     "Econ": econ,
//     "W": w,
//     "R": r,
//     "M": m,
//     "O": o,
//     "bowler": bowler,
//     "pid": pid,
//   };
// }
//
// class Fielding {
//   Fielding({
//     this.title,
//     this.scores,
//   });
//
//   String title;
//   List<FieldingScore> scores;
//
//   factory Fielding.fromJson(Map<String, dynamic> json) => Fielding(
//     title: json["title"],
//     scores: List<FieldingScore>.from(json["scores"].map((x) => FieldingScore.fromJson(x))),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "title": title,
//     "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
//   };
// }
//
// class FieldingScore {
//   FieldingScore({
//     this.name,
//     this.runout,
//     this.stumped,
//     this.bowled,
//     this.lbw,
//     this.scoreCatch,
//     this.pid,
//   });
//
//   String name;
//   int runout;
//   int stumped;
//   int bowled;
//   int lbw;
//   int scoreCatch;
//   String pid;
//
//   factory FieldingScore.fromJson(Map<String, dynamic> json) => FieldingScore(
//     name: json["name"],
//     runout: json["runout"],
//     stumped: json["stumped"],
//     bowled: json["bowled"],
//     lbw: json["lbw"],
//     scoreCatch: json["catch"],
//     pid: json["pid"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "name": name,
//     "runout": runout,
//     "stumped": stumped,
//     "bowled": bowled,
//     "lbw": lbw,
//     "catch": scoreCatch,
//     "pid": pid,
//   };
// }
//
// class Team {
//   Team({
//     this.players,
//     this.name,
//   });
//
//   List<ManOfTheMatch> players;
//   String name;
//
//   factory Team.fromJson(Map<String, dynamic> json) => Team(
//     players: List<ManOfTheMatch>.from(json["players"].map((x) => ManOfTheMatch.fromJson(x))),
//     name: json["name"],
//   );
//
//   Map<String, dynamic> toJson() => {
//     "players": List<dynamic>.from(players.map((x) => x.toJson())),
//     "name": name,
//   };
// }


// To parse this JSON data, do
//
//     final liveScore = liveScoreFromJson(jsonString);

import 'dart:convert';

LiveScore liveScoreFromJson(String str) => LiveScore.fromJson(json.decode(json.decode((str))));

String liveScoreToJson(LiveScore data) => json.encode(data.toJson());

class LiveScore {
  LiveScore({
    this.matchId,
    this.stats,
    this.team2Image,
    this.team2,
    this.matchStarted,
    this.team1,
    this.matchDate,
    this.score,
    this.name,
    this.team1Image,
  });

  String matchId;
  Stats stats;
  String team2Image;
  String team2;
  bool matchStarted;
  String team1;
  String matchDate;
  LiveScoreScore score;
  String name;
  String team1Image;

  factory LiveScore.fromJson(Map<String, dynamic> json) => LiveScore(
    matchId: json["matchId"],
    stats: Stats.fromJson(json["stats"]),
    team2Image: json["team-2-image"],
    team2: json["team-2"],
    matchStarted: json["matchStarted"],
    team1: json["team-1"],
    matchDate: json["matchDate"],
    score: LiveScoreScore.fromJson(json["score"]),
    name: json["name"],
    team1Image: json["team-1-image"],
  );

  Map<String, dynamic> toJson() => {
    "matchId": matchId,
    "stats": stats.toJson(),
    "team-2-image": team2Image,
    "team-2": team2,
    "matchStarted": matchStarted,
    "team-1": team1,
    "matchDate": matchDate,
    "score": score.toJson(),
    "name": name,
    "team-1-image": team1Image,
  };
}

class LiveScoreScore {
  LiveScoreScore({
    this.stat,
    this.score,
    this.description,
    this.matchStarted,
    this.team1,
    this.team2,
    this.v,
    this.ttl,
    this.provider,
    this.creditsLeft,
  });

  String stat;
  String score;
  String description;
  bool matchStarted;
  String team1;
  String team2;
  String v;
  int ttl;
  ProviderData provider;
  int creditsLeft;

  factory LiveScoreScore.fromJson(Map<String, dynamic> json) => LiveScoreScore(
    stat: json["stat"],
    score: json["score"],
    description: json["description"],
    matchStarted: json["matchStarted"],
    team1: json["team-1"],
    team2: json["team-2"],
    v: json["v"],
    ttl: json["ttl"],
    provider: ProviderData.fromJson(json["provider"]),
    creditsLeft: json["creditsLeft"],
  );

  Map<String, dynamic> toJson() => {
    "stat": stat,
    "score": score,
    "description": description,
    "matchStarted": matchStarted,
    "team-1": team1,
    "team-2": team2,
    "v": v,
    "ttl": ttl,
    "provider": provider.toJson(),
    "creditsLeft": creditsLeft,
  };
}

class ProviderData {
  ProviderData({
    this.source,
    this.url,
    this.pubDate,
  });

  String source;
  String url;
  DateTime pubDate;

  factory ProviderData.fromJson(Map<String, dynamic> json) => ProviderData(
    source: json["source"],
    url: json["url"],
    pubDate: DateTime.parse(json["pubDate"]),
  );

  Map<String, dynamic> toJson() => {
    "source": source,
    "url": url,
    "pubDate": pubDate.toIso8601String(),
  };
}

class Stats {
  Stats({
    this.dateTimeGmt,
    this.data,
    this.cache3,
    this.creditsLeft,
    this.v,
    this.ttl,
    this.provider,
  });

  DateTime dateTimeGmt;
  Data data;
  bool cache3;
  int creditsLeft;
  String v;
  int ttl;
  ProviderData provider;

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
    dateTimeGmt: DateTime.parse(json["dateTimeGMT"]),
    data: Data.fromJson(json["data"]),
    cache3: json["cache3"],
    creditsLeft: json["creditsLeft"],
    v: json["v"],
    ttl: json["ttl"],
    provider: ProviderData.fromJson(json["provider"]),
  );

  Map<String, dynamic> toJson() => {
    "dateTimeGMT": dateTimeGmt.toIso8601String(),
    "data": data.toJson(),
    "cache3": cache3,
    "creditsLeft": creditsLeft,
    "v": v,
    "ttl": ttl,
    "provider": provider.toJson(),
  };
}

class Data {
  Data({
    this.fielding,
    this.bowling,
    this.batting,
    this.team,
    this.manOfTheMatch,
    this.tossWinnerTeam,
    this.winnerTeam,
    this.matchStarted,
  });

  List<Fielding> fielding;
  List<Bowling> bowling;
  List<Batting> batting;
  List<Team> team;
  ManOfTheMatch manOfTheMatch;
  String tossWinnerTeam;
  String winnerTeam;
  bool matchStarted;

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    fielding: List<Fielding>.from(json["fielding"].map((x) => Fielding.fromJson(x))),
    bowling: List<Bowling>.from(json["bowling"].map((x) => Bowling.fromJson(x))),
    batting: List<Batting>.from(json["batting"].map((x) => Batting.fromJson(x))),
    team: List<Team>.from(json["team"].map((x) => Team.fromJson(x))),
    manOfTheMatch: (json["man-of-the-match"] != ' ' && json["man-of-the-match"] != '' && json["man-of-the-match"] !=null ) ?ManOfTheMatch.fromJson(json["man-of-the-match"]):null,
    tossWinnerTeam: json["toss_winner_team"],
    winnerTeam: json["winner_team"],
    matchStarted: json["matchStarted"],
  );

  Map<String, dynamic> toJson() => {
    "fielding": List<dynamic>.from(fielding.map((x) => x.toJson())),
    "bowling": List<dynamic>.from(bowling.map((x) => x.toJson())),
    "batting": List<dynamic>.from(batting.map((x) => x.toJson())),
    "team": List<dynamic>.from(team.map((x) => x.toJson())),
    "man-of-the-match": manOfTheMatch.toJson(),
    "toss_winner_team": tossWinnerTeam,
    "winner_team": winnerTeam,
    "matchStarted": matchStarted,
  };
}

class Batting {
  Batting({
    this.scores,
    this.title,
  });

  List<BattingScore> scores;
  String title;

  factory Batting.fromJson(Map<String, dynamic> json) => Batting(
    scores: List<BattingScore>.from(json["scores"].map((x) => BattingScore.fromJson(x))),
    title: json["title"],
  );

  Map<String, dynamic> toJson() => {
    "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
    "title": title,
  };
}

class BattingScore {
  BattingScore({
    this.dismissalBy,
    this.dismissal,
    this.sr,
    this.the6S,
    this.the4S,
    this.m,
    this.b,
    this.r,
    this.dismissalInfo,
    this.batsman,
    this.pid,
  });

  dynamic dismissalBy;
  // Dismissal dismissal;
  String dismissal;
  int sr;
  int the6S;
  int the4S;
  int m;
  int b;
  int r;
  String dismissalInfo;
  String batsman;
  String pid;

  factory BattingScore.fromJson(Map<String, dynamic> json) => BattingScore(
    dismissalBy: json["dismissal-by"] != null ? json["dismissal-by"]:null,
    // dismissal: dismissalValues.map[json["dismissal"]],
    dismissal: json["dismissal"],
    sr: json["SR"],
    the6S: json["6s"],
    the4S: json["4s"],
    m: json["M"],
    b: json["B"],
    r: json["R"],
    dismissalInfo: json["dismissal-info"],
    batsman: json["batsman"],
    pid: json["pid"],
  );

  Map<String, dynamic> toJson() => {
    "dismissal-by": dismissalBy != null ? dismissalBy:null,
    // "dismissal": dismissalValues.reverse[dismissal],
    "dismissal": dismissal,
    "SR": sr,
    "6s": the6S,
    "4s": the4S,
    "M": m,
    "B": b,
    "R": r,
    "dismissal-info": dismissalInfo,
    "batsman": batsman,
    "pid": pid,
  };
}

enum Dismissal { CATCH, NOT_OUT, CATCH_BOWLED, RUNOUT }

final dismissalValues = EnumValues({
  "catch": Dismissal.CATCH,
  "catch & bowled": Dismissal.CATCH_BOWLED,
  "not out": Dismissal.NOT_OUT,
  "runout": Dismissal.RUNOUT
});

class ManOfTheMatch {
  ManOfTheMatch({
    this.name,
    this.pid,
  });

  String name;
  String pid;

  factory ManOfTheMatch.fromJson(Map<String, dynamic> json) => ManOfTheMatch(
    name: json["name"],
    pid: json["pid"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "pid": pid,
  };
}

class Bowling {
  Bowling({
    this.scores,
    this.title,
  });

  List<BowlingScore> scores;
  String title;

  factory Bowling.fromJson(Map<String, dynamic> json) => Bowling(
    scores: List<BowlingScore>.from(json["scores"].map((x) => BowlingScore.fromJson(x))),
    title: json["title"],
  );

  Map<String, dynamic> toJson() => {
    "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
    "title": title,
  };
}

class BowlingScore {
  BowlingScore({
    this.nb,
    this.wd,
    this.the6S,
    this.the4S,
    this.the0S,
    this.econ,
    this.w,
    this.r,
    this.m,
    this.o,
    this.bowler,
    this.pid,
  });

  String nb;
  String wd;
  int the6S;
  int the4S;
  int the0S;
  String econ;
  String w;
  String r;
  String m;
  String o;
  String bowler;
  String pid;

  factory BowlingScore.fromJson(Map<String, dynamic> json) => BowlingScore(
    nb: json["NB"],
    wd: json["WD"],
    the6S: json["6s"],
    the4S: json["4s"],
    the0S: json["0s"],
    econ: json["Econ"],
    w: json["W"],
    r: json["R"],
    m: json["M"],
    o: json["O"],
    bowler: json["bowler"],
    pid: json["pid"],
  );

  Map<String, dynamic> toJson() => {
    "NB": nb,
    "WD": wd,
    "6s": the6S,
    "4s": the4S,
    "0s": the0S,
    "Econ": econ,
    "W": w,
    "R": r,
    "M": m,
    "O": o,
    "bowler": bowler,
    "pid": pid,
  };
}

class Fielding {
  Fielding({
    this.title,
    this.scores,
  });

  String title;
  List<FieldingScore> scores;

  factory Fielding.fromJson(Map<String, dynamic> json) => Fielding(
    title: json["title"],
    scores: List<FieldingScore>.from(json["scores"].map((x) => FieldingScore.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "scores": List<dynamic>.from(scores.map((x) => x.toJson())),
  };
}

class FieldingScore {
  FieldingScore({
    this.name,
    this.runout,
    this.stumped,
    this.bowled,
    this.lbw,
    this.scoreCatch,
    this.pid,
  });

  String name;
  int runout;
  int stumped;
  int bowled;
  int lbw;
  int scoreCatch;
  String pid;  //var

  factory FieldingScore.fromJson(Map<String, dynamic> json) => FieldingScore(
    name: json["name"],
    runout: json["runout"],
    stumped: json["stumped"],
    bowled: json["bowled"],
    lbw: json["lbw"],
    scoreCatch: json["catch"],
    pid: json["pid"],
  );

  Map<String, dynamic> toJson() => {
    "name": name,
    "runout": runout,
    "stumped": stumped,
    "bowled": bowled,
    "lbw": lbw,
    "catch": scoreCatch,
    "pid": pid,
  };
}

class Team {
  Team({
    this.players,
    this.name,
  });

  List<ManOfTheMatch> players;
  String name;

  factory Team.fromJson(Map<String, dynamic> json) => Team(
    players: List<ManOfTheMatch>.from(json["players"].map((x) => ManOfTheMatch.fromJson(x))),
    name: json["name"],
  );

  Map<String, dynamic> toJson() => {
    "players": List<dynamic>.from(players.map((x) => x.toJson())),
    "name": name,
  };
}

class EnumValues<T> {
  Map<String, T> map;
  Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    if (reverseMap == null) {
      reverseMap = map.map((k, v) => new MapEntry(v, k));
    }
    return reverseMap;
  }
}
