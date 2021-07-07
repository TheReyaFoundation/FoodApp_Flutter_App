// To parse this JSON data, do
//
//     final youtubeVideos = youtubeVideosFromJson(jsonString);

import 'dart:convert';

List<YoutubeVideos> youtubeVideosFromJson(String str) =>
    List<YoutubeVideos>.from(
        json.decode(str).map((x) => YoutubeVideos.fromJson(x)));

String youtubeVideosToJson(List<YoutubeVideos> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

String utf8convert(String text) {
  List<int> bytes = text.toString().codeUnits;
  return utf8.decode(bytes);
}

class YoutubeVideos {
  YoutubeVideos({
    this.thumbnails,
    this.uploadedDate,
    this.playlistId,
    this.description,
    this.id,
    this.title,
  });

  String thumbnails;
  DateTime uploadedDate;
  String playlistId;
  String description;
  String id;
  String title;

  factory YoutubeVideos.fromJson(Map<String, dynamic> json) => YoutubeVideos(
        thumbnails: json["thumbnailUrl"],
        uploadedDate: DateTime.parse(json["uploadedDate"]),
        playlistId: json["playlistId"],
        description: utf8convert(json["description"]),
        id: json["videoId"],
        title: utf8convert(json["title"]),
      );

  Map<String, dynamic> toJson() => {
        "thumbnails": thumbnails,
        "uploadedDate": uploadedDate.toIso8601String(),
        "playlistId": playlistId,
        "description": description,
        "id": id,
        "title": title,
      };
}
