import 'dart:convert';
import 'dart:typed_data';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

class UploadS3 {
  // Future<String> uploadFile({@required filePicked}) async {
  //   var fileName = basename(filePicked.path);
  //   Uint8List byteData = await filePicked.readAsBytes();
  //   String url =
  //       'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/s3/getPresignedUrl';

  //   Map postBodyToGetPresignedUrl = {
  //     "bucketName": "foodapp-upload",
  //     "fileKey": "foodapp/$fileName",
  //     "requestType": "put"
  //   };

  //   NetworkHelper networkHelper = NetworkHelper();
  //   http.Response response = await networkHelper.postData(
  //       url: url, postBody: postBodyToGetPresignedUrl);
  //   if (response != null) {
  //     String presignedUploadUrl = jsonDecode(response.body)['url'];
  //     // try uploading
  //     http.Response uploadFile =
  //         await http.put(presignedUploadUrl, body: byteData);
  //     if (uploadFile.statusCode == 200) {
  //       return fileName;
  //     } else {
  //       return null;
  //     }
  //   } else {
  //     return null;
  //   }
  // }

  //for adding image of dish in chef section on dev
  /*Future<String> uploadFile(
      {@required filePicked, @required String productName}) async {
    var fileName = basename(filePicked.path);
    Uint8List byteData = await filePicked.readAsBytes();
    String url = kApiBaseUrl + '/s3/getImagePresignedUrl/';

    Map postBodyToGetPresignedUrl = {
      "providerId": PreferenceUtils.getString('userId'),
      "product_name": productName,
      "fileKey": fileName,
      "requestType": "put"
    };

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.postData(
        url: url, postBody: postBodyToGetPresignedUrl);
    if (response != null) {
      String presignedUploadUrl = jsonDecode(response.body)['url'];
      // try uploading
      http.Response uploadFile =
      await http.put(presignedUploadUrl, body: byteData);
      if (uploadFile.statusCode == 200) {
        return fileName;
      } else {
        print(null);
        return null;
      }
    } else {
      print("2nd null");
      return null;
    }
  }*/

  //for adding image of dish in chef section on prod
  Future<String> uploadFile(
      {@required filePicked, @required String productName}) async {
    var fileName = basename(filePicked.path);
    print("filjsnsjh nameeee ------- $fileName");
    Uint8List byteData = await filePicked.readAsBytes();
    // String url = kApiBaseUrl + '/s3/getImagePresignedUrl/';
    String url = 'https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release/s3/getImagePresignedUrl/';

    Map postBodyToGetPresignedUrl = {
      "providerId": PreferenceUtils.getString('userId'),
      "product_name": productName,
      "fileKey": fileName,
      "requestType": "put"
    };

    NetworkHelper networkHelper = NetworkHelper();
    http.Response response = await networkHelper.postDataForImageUpload(
        url: url, postBody: postBodyToGetPresignedUrl);
    if (response != null) {
      String presignedUploadUrl = jsonDecode(response.body)['url'];
      print("presignedUploadUrl-------------------$presignedUploadUrl");
      // try uploading
      print("bytteeeData --------$byteData");
      http.Response uploadFile =
          await http.put(presignedUploadUrl, body: byteData);
      print("UploadFile.statuscode--------${uploadFile.statusCode}");
      print("UploadFile.statuscode--------${uploadFile.reasonPhrase}");
      if (uploadFile.statusCode == 200) {
        print("UploadFile.statuscode inside 200--------${uploadFile.statusCode}");
        print("fileeeenaaammemmeee---------$fileName");
        return fileName;
      } else {
        print(null);
        return null;
      }
    } else {
      print("2nd null");
      return null;
    }
  }
}

