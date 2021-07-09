import 'dart:convert';

class CircViewNewVideoPost {
  String _createdDate;

  String _updatedDate;

  String _mediaType;

  String _mediaUrl;

  String _permalink;

  String _thumbnailUrl;

  String _timestamp;

  String _caption;

  String get createdDate => _createdDate;

  String get updatedDate => _updatedDate;

  String get mediaType => _mediaType;

  String get mediaUrl => _mediaUrl;

  String get permalink => _permalink;

  String get thumbnailUrl => _thumbnailUrl;

  String get timestamp => _timestamp;

  String get caption => _caption;

  CircViewNewVideoPost(
      {String createdDate,
      String updatedDate,
      String mediaType,
      String mediaUrl,
      String permalink,
      String thumbnailUrl,
      String timestamp,
      String caption}) {
    _createdDate = createdDate;
    _updatedDate = updatedDate;
    _mediaType = mediaType;
    _mediaUrl = mediaUrl;
    _permalink = permalink;
    _thumbnailUrl = thumbnailUrl;
    _timestamp = timestamp;
    _caption = caption;
  }

  String utf8convert(String text) {
    List<int> bytes = text.toString().codeUnits;
    return utf8.decode(bytes);
  }

  CircViewNewVideoPost.fromJson(dynamic json) {
    _createdDate = json["createdDate"];
    _updatedDate = json["updatedDate"];
    _mediaType = json["media_type"];
    _mediaUrl = json["media_url"];
    _permalink = json["permalink"]??"";
    _thumbnailUrl = json["thumbnail_url"];
    _timestamp = json["timestamp"];
    _caption = utf8convert(json["caption"]);

  }

  Map<String, dynamic> toJson() {
    var map = <String, dynamic>{};

    map["createdDate"] = _createdDate;
    map["updatedDate"] = _updatedDate;
    map["mediaType"] = _mediaType;
    map["mediaUrl"] = _mediaUrl;
    map["permalink"] = _permalink;
    map["thumbnailUrl"] = _thumbnailUrl;
    map["timestamp"] = _timestamp;
    map["caption"] = _caption;
    return map;
  }
}
