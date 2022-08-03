// To parse this JSON data, do
//
//     final imageLibraryModel = imageLibraryModelFromJson(jsonString);

import 'dart:convert';

ImageLibraryModel imageLibraryModelFromJson(String str) => ImageLibraryModel.fromJson(json.decode(str));

String imageLibraryModelToJson(ImageLibraryModel data) => json.encode(data.toJson());

class ImageLibraryModel {
    ImageLibraryModel({
        required this.message,
        required this.res,
    });

    String message;
    List<Re> res;

    factory ImageLibraryModel.fromJson(Map<String, dynamic> json) => ImageLibraryModel(
        message: json["message"],
        res: List<Re>.from(json["Res"].map((x) => Re.fromJson(x))),
    );

    Map<String, dynamic> toJson() => {
        "message": message,
        "Res": List<dynamic>.from(res.map((x) => x.toJson())),
    };
}

class Re {
    Re({
        required this.key,
        required this.lastModified,
        required this.eTag,
        required this.size,
        required this.storageClass,
        required this.owner,
        required this.url,
    });

    String key;
    DateTime lastModified;
    String eTag;
    int size;
    String storageClass;
    Owner owner;
    String url;

    factory Re.fromJson(Map<String, dynamic> json) => Re(
        key: json["Key"],
        lastModified: DateTime.parse(json["LastModified"]),
        eTag: json["ETag"],
        size: json["Size"],
        storageClass: json["StorageClass"],
        owner: Owner.fromJson(json["Owner"]),
        url: json["Url"],
    );

    Map<String, dynamic> toJson() => {
        "Key": key,
        "LastModified": lastModified.toIso8601String(),
        "ETag": eTag,
        "Size": size,
        "StorageClass": storageClass,
        "Owner": owner.toJson(),
        "Url": url,
    };
}

class Owner {
    Owner({
        required this.id,
    });

    String id;

    factory Owner.fromJson(Map<String, dynamic> json) => Owner(
        id: json["ID"],
    );

    Map<String, dynamic> toJson() => {
        "ID": id,
    };
}
