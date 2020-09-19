import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/cupertino.dart';
import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart';

class UploadS3 {
  Future<String> uploadFile({@required PickedFile filePicked}) async {
    var fileName = basename(filePicked.path);
    Uint8List byteData = await filePicked.readAsBytes();
    String url =
        'https://yhoq67i030.execute-api.ap-south-1.amazonaws.com/dev/s3/getPresignedUrl';

    Map postBodyToGetPresignedUrl = {
      "bucketName": "foodapp-upload",
      "fileKey": "foodapp/$fileName",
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
        return null;
      }
    } else {
      return null;
    }
  }
}
