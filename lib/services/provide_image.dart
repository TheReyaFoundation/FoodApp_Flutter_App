import 'dart:convert';

import 'package:http/http.dart' as http;

import 'network_helper.dart';

class ProvideImage {
  String url =
      'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/s3/getPresignedUrl';

  Future<String> getImageUrl(fileName) async {
    Map postBodyToGetFileUrl = {
      "bucketName": "foodapp-upload",
      "fileKey": "foodapp/$fileName",
      "requestType": "get"
    };
    NetworkHelper networkHelper = NetworkHelper();
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBodyToGetFileUrl);
    if (response != null) {
      String fileUrl = jsonDecode(response.body)['url'];
      return fileUrl;
    } else {
      return null;
    }
  }

  Future<List> getImageUrlList(List<String> imageList) async {
    List<String> newList = [];
    for (String fileName in imageList) {
      String imageUrl = await getImageUrl(fileName);
      if (imageUrl != null) {
        newList.add(imageUrl);
      }
    }
    return newList;
  }
}
