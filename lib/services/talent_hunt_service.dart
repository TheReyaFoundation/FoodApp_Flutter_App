import 'package:foodapp_master/services/network_helper.dart';
import 'package:http/http.dart' as http;
import 'package:foodapp_master/utilities/api_endpoints.dart';
import 'package:foodapp_master/models/talent_hunt_model.dart';
import 'dart:convert';

class TalentHuntService{

  static final networkHelper = NetworkHelper();

  static Future<Map<String,dynamic>>registerForTalentHunt(TalentHuntModel talentHuntModel) async {
    http.Response response = await networkHelper.putData(url: ApiEndpoints.talentHuntUrl,putBody: talentHuntModel.toJson());
    if(response.statusCode == 200 || response.statusCode == 201){
      Map<String, dynamic> jsonDecodedData = jsonDecode(response.body);
      return jsonDecodedData;
    }
    else{
      return null;
    }
  }

}