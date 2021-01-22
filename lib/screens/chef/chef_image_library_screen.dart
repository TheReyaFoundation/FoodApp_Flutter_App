import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:foodapp_master/providers/library_image_provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ChefImageLibraryScreen extends StatefulWidget {
  @override
  _ChefImageLibraryScreenState createState() => _ChefImageLibraryScreenState();
}

class _ChefImageLibraryScreenState extends State<ChefImageLibraryScreen> {
  final TextEditingController searchText = TextEditingController();

  List<String> selectedImages = [];

  void addToSelected(var data) {
    if (isExists(data)) {
      setState(() {
        selectedImages.remove(data.key);
      });
    } else {
      setState(() {
        selectedImages.add(data.key);
      });
    }
  }

  bool isExists(var data) {
    if (selectedImages.contains(data.key)) {
      return true;
    } else {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LibraryImageProvider(),
      child: Scaffold(
          appBar: AppBar(
            title: Text('Image Library'),
            actions: [
              IconButton(
                  onPressed: null,
                  icon: Text(selectedImages.length.toString())),
              if (selectedImages.length > 0)
                IconButton(
                  onPressed: () {
                    Navigator.pop(context, selectedImages);
                  },
                  icon: Icon(Icons.done),
                )
            ],
          ),
          body: Consumer<LibraryImageProvider>(
            builder: (context, data, child) {
              return data.isLoading == false
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: Column(
                        children: [
                          SizedBox(height: 20.0),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: searchText,
                                  decoration: InputDecoration(
                                      filled: true,
                                      border: InputBorder.none,
                                      hintText: 'Search images'),
                                  onEditingComplete: () {
                                    var searchString = searchText.text != ''
                                        ? searchText.text
                                        : null;
                                    data.fetchImages(
                                        searchString: searchString);
                                  },
                                ),
                              ),
                              SizedBox(width: 10.0),
                              IconButton(
                                icon: Icon(Icons.search),
                                color: Theme.of(context).accentColor,
                                onPressed: () {
                                  var searchString = searchText.text != ''
                                      ? searchText.text
                                      : null;
                                  data.fetchImages(searchString: searchString);
                                },
                              )
                            ],
                          ),
                          SizedBox(height: 10.0),
                          if (data.liabraryImages.length > 0)
                            Expanded(
                              child: GridView.count(
                                padding: EdgeInsets.symmetric(vertical: 10.0),
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                crossAxisCount: 2,
                                children: List.generate(
                                    data.liabraryImages.length, (index) {
                                  return InkWell(
                                    onTap: () {
                                      addToSelected(data.liabraryImages[index]);
                                    },
                                    onLongPress: () {
                                      addToSelected(data.liabraryImages[index]);
                                    },
                                    child: CachedNetworkImage(
                                      fit: BoxFit.cover,
                                      imageUrl: data.liabraryImages[index].url,
                                      placeholder: (context, url) =>
                                          CircularProgressIndicator(),
                                      errorWidget: (context, url, error) =>
                                          Icon(Icons.error),
                                      color: Colors.black.withOpacity(0.1),
                                      colorBlendMode:
                                          isExists(data.liabraryImages[index])
                                              ? BlendMode.dstATop
                                              : BlendMode.color,
                                    ),
                                  );
                                }),
                              ),
                            ),
                          if (data.liabraryImages.length < 1)
                            Center(
                              child: Column(
                                children: [
                                  SizedBox(height: 40.0),
                                  Text('No images found'),
                                ],
                              ),
                            )
                        ],
                      ),
                    )
                  : Center(
                      child: CircularProgressIndicator(),
                    );
            },
          )),
    );
  }
}
