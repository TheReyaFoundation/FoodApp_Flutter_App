import 'dart:convert';
import 'package:http/http.dart' as http;
import 'network_helper.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:foodapp_master/utilities/constants.dart';

class ProvideImage {
  // String url =
  //     'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/s3/getPresignedUrl';

  // String url = kApiBaseUrl + '/s3/getImagePresignedUrl/';
  String url = 'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release/s3/getImagePresignedUrl/';

  // Future<String> getImageUrl(fileName) async {
  //   Map postBodyToGetFileUrl = {
  //     "bucketName": "foodapp-upload",
  //     "fileKey": "foodapp/$fileName",
  //     "requestType": "get"
  //   };
  //   NetworkHelper networkHelper = NetworkHelper();
  //   http.Response response =
  //       await networkHelper.postData(url: url, postBody: postBodyToGetFileUrl);
  //   if (response != null) {
  //     String fileUrl = jsonDecode(response.body)['url'];
  //     return fileUrl;
  //   } else {
  //     return null;
  //   }
  // }

  //for adding image of dish in chef section on dev
  /*Future<String> getImageUrl(keyData) async {
    String url = kApiBaseUrl + '/s3/getImagePresignedUrl/';
    try {
      List keySplit = keyData.split('/');
      Map postBodyToGetFileUrl = {
        "providerId": keySplit.first,
        "product_name": keySplit[1],
        "fileKey": keySplit.last,
        "requestType": "get"
      };
      NetworkHelper networkHelper = NetworkHelper();
      http.Response response = await networkHelper.postData(
          url: url, postBody: postBodyToGetFileUrl);
      if (response != null) {
        String fileUrl = jsonDecode(response.body)['url'];
        return fileUrl;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }*/


  //for adding image of dish in chef section on prod
  Future<String> getImageUrl(keyData) async {
    // String url = kApiBaseUrl + '/s3/getImagePresignedUrl/';
    String url = 'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release/s3/getImagePresignedUrl/';
    try {
      List keySplit = keyData.split('/');
      Map postBodyToGetFileUrl = {
        "providerId": keySplit.first,
        "product_name": keySplit[1],
        "fileKey": keySplit.last,
        "requestType": "get"
      };
      NetworkHelper networkHelper = NetworkHelper();
      http.Response response = await networkHelper.postDataForImageUpload(
          url: url, postBody: postBodyToGetFileUrl);
      if (response != null) {
        String fileUrl = jsonDecode(response.body)['url'];
        return fileUrl;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List> getImageUrlList(List<String> imageList) async {
    List<String> newList = [];
    for (String item in imageList) {
      String imageUrl = await getImageUrl(item);
      if (imageUrl != null) {
        newList.add(imageUrl);
      }
    }
    return newList;
  }

  // Future<List> getImageUrlList(List<String> imageList) async {
  //   List<String> newList = [];
  //   for (String fileName in imageList) {
  //     String imageUrl = await getImageUrl(fileName);
  //     if (imageUrl != null) {
  //       newList.add(imageUrl);
  //     }
  //   }
  //   return newList;
  // }
}
