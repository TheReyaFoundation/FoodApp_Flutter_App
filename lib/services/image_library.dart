import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/image_library_model.dart';
import '../utilities/constants.dart';
import '../utilities/shared_pref/shared_pref_util.dart';
import 'network_helper.dart';

class ImageLibrary {
  static Future<ImageLibraryModel?> fetchImages({String? searchString}) async {
    String url = '$kApiBaseUrl/s3/listAllImages';
    NetworkHelper networkHelper = NetworkHelper();
    Map postBody = {
      "dishName": searchString ?? 'none',
      "providerId": PreferenceUtils.getString('userId')
    };
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    print("-----00000000000-----");
    print(url);
    print(postBody);
    if (response.statusCode == 200) {
      ImageLibraryModel data =
          ImageLibraryModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }
}
