import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/locationHelper.dart';

class LocationSearch extends SearchDelegate {
  String location = '';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = '';
        },
      )
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(
        Icons.arrow_back,
      ),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    // throw UnimplementedError();
    return const SizedBox();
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
                  leading: const Icon(Icons.location_on),
                  title: Text((snapshot.data as Map)['Address'].toString()),
                );
              } else {
                return const Center(child: CircularProgressIndicator());
              }
            } else {
              return const Center(child: CircularProgressIndicator());
            }
          });
    } else {
      return const SizedBox();
    }
  }
}
