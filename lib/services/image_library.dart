import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/ImageLibraryModel.dart';
import '../utilities/constants.dart';
import '../utilities/shared_pref/shared_pref_util.dart';
import 'network_helper.dart';

class ImageLibrary {
  static Future<ImageLibraryModel> fetchImages({String searchString}) async {
    String url = kApiBaseUrl + '/s3/listAllImages';
    // print(url);
    // print("00000000000000");

    NetworkHelper networkHelper = NetworkHelper();
    Map postBody = {
      "dishName": searchString ?? 'none',
      "providerId": PreferenceUtils.getString('userId')
    };
    // print(" ---------------url: $url,ss: $searchString , body: $postBody -----");
    http.Response response =
        await networkHelper.postData(url: url, postBody: postBody);
    // print(response.body);
    // print("lllllllllll");
    if (response.statusCode == 200) {
      ImageLibraryModel data =
          ImageLibraryModel.fromJson(jsonDecode(response.body));

      return data;
    } else {
      return null;
    }
  }
}
