import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/customer_home_screen.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationSearch extends SearchDelegate {
  String location = 'Panjim';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: Icon(
        Icons.arrow_back,
      ),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    throw UnimplementedError();
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query != '') {
      return FutureBuilder(
          future: LocationHelper().getSearchedLocation(query),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.data != null) {
                return ListTile(
                  onTap: () async {
                    SharedPreferences prefs =
                        await SharedPreferences.getInstance();
                    prefs.setString(
                        'searchedLocation', jsonEncode(snapshot.data));
                    close(context, true);
                  },
                  leading: Icon(Icons.location_on),
                  title: Text(snapshot.data['Address'].toString() ?? ''),
                );
              } else {
                return Center(child: CircularProgressIndicator());
              }
            } else {
              return Center(child: CircularProgressIndicator());
            }
          });
    } else {
      return SizedBox();
    }
  }
}
