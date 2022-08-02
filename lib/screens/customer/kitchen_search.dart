import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class KitchenSearch extends SearchDelegate {
  KitchenSearch({required this.chefs, required this.userData});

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
    List? chefsList = chefs
        ?.where((element) =>
            element['fullName'] != null &&
            element['fullName'].toLowerCase().contains(query.toLowerCase()))
        ?.toList();

    // print(chefsList);

    return ListView.builder(
      itemCount: chefsList?.length ?? 0,
      itemBuilder: (context, index) {
        return ListTile(
          leading: Icon(Icons.restaurant_menu),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text((chefsList as Map)[index]['fullName'] ?? ''),
              Text(
                (chefsList as Map)[index]['street'] ?? '',
                style: TextStyle(fontSize: 10.0),
              )
            ],
          ),
          trailing: userData['joinedProviderIds'] != null &&
                  userData['joinedProviderIds']
                      .contains((chefsList as Map)[index]['userId'])
              ? SizedBox()
              : IconButton(
                  onPressed: () async {
                    close(context, (chefsList as Map)[index]['userId']);
                  },
                  icon: Icon(Icons.add),
                ),
        );
      },
    );
  }
}
