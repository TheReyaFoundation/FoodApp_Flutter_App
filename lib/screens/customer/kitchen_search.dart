import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/all_chef.dart';
import 'package:foodapp_master/services/locationHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';

class KitchenSearch extends SearchDelegate {
  KitchenSearch({this.chefs});

  final List chefs;
  @override
  String get searchFieldLabel => "Search Chef Name";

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
    List chefsList = chefs
        .where((element) =>
            element['fullName'] != null &&
            element['fullName'].toLowerCase().contains(query.toLowerCase()))
        .toList();
    return ListView.builder(
      itemCount: chefsList.length,
      itemBuilder: (context, index) {
        return ListTile(
          leading: Icon(Icons.restaurant_menu),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(chefsList[index]['fullName'] ?? ''),
              Text(
                chefsList[index]['street'] ?? '',
                style: TextStyle(fontSize: 10.0),
              )
            ],
          ),
          trailing: IconButton(
            onPressed: () {},
            icon: Icon(Icons.add),
          ),
        );
      },
    );
  }
}

// FutureBuilder(
// future: LocationHelper().getSearchedLocation(query),
// builder: (context, snapshot) {
// if (snapshot.connectionState == ConnectionState.done) {
// if (snapshot.data != null) {
// return ListTile(
// onTap: () async {
// SharedPreferences prefs =
// await SharedPreferences.getInstance();
// prefs.setString(
// 'searchedLocation', jsonEncode(snapshot.data));
// close(context, true);
// },
// leading: Icon(Icons.location_on),
// title: Text(snapshot.data['Address'].toString() ?? ''),
// );
// } else {
// return Center(child: CircularProgressIndicator());
// }
// } else {
// return Center(child: CircularProgressIndicator());
// }
// });
