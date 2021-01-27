import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/models/ImageLibraryModel.dart';
import 'package:http/http.dart' as http;
import 'network_helper.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'dart:convert';

class ImageLibrary {
  static Future<ImageLibraryModel> fetchImages({String searchString}) async {
    String url = kApiBaseUrl + '/s3/listAllImages?appId=cricview_ecom';
    NetworkHelper networkHelper = NetworkHelper();
    Map postBody = {
      "dishName": searchString ?? 'none',
      "providerId": PreferenceUtils.getString('userId')
    };
    http.Response response =
    await networkHelper.postData(url: url, postBody: postBody);
    if (response.statusCode == 200) {
      ImageLibraryModel data =
      ImageLibraryModel.fromJson(jsonDecode(response.body));
      return data;
    } else {
      return null;
    }
  }
}