import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:foodapp_master/utilities/constants.dart';
import 'dart:convert';

class ReviewRatingHandler{
  static final networkHelper = NetworkHelper();

  static Future<Map<String,dynamic>> createReview(Map<String,dynamic> data) async {
    http.Response response = await networkHelper.postData(url: createReviewUrl ,postBody: data);
    print(response.body);
    if(response.statusCode == 200 || response.statusCode == 201){
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      return jsonDecodedData;
    }
    else{
      return null;
    }
  }

  static Future<Map<String,dynamic>> getReviewsByProductId(String productId) async {
    print(productId);
    http.Response response = await networkHelper.getData(getReviewForProductId(productId));
    // http.Response response = await http.get(
    //   "https://xhlnia59l5.execute-api.us-east-2.amazonaws.com/release/getReviewById/18ed9ab0-0e14-482e-86d6-1ce78af1c381?appId=cricview_ecom"
    // , headers: kApiHeaders);
    print(response.body);
    if(response.statusCode == 200 || response.statusCode == 201){
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      return jsonDecodedData;
    }
    else{
      return null;
    }
  }
}