import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/customer_fav_kitchen_screen.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/constants.dart';

class KitchenSearch extends SearchDelegate {
  KitchenSearch({this.chefs, this.userData});

  final List chefs;
  final Map userData;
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
    // throw UnimplementedError();
    return SizedBox();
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
          trailing:
              userData['joinedProviderIds'].contains(chefsList[index]['userId'])
                  ? SizedBox()
                  : IconButton(
                      onPressed: () async {
                        close(context, chefsList[index]['userId']);
                      },
                      icon: Icon(Icons.add),
                    ),
        );
      },
    );
  }
}
