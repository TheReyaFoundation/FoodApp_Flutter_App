import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/library_image_provider.dart';

class ChefImageLibraryScreen extends StatefulWidget {
  const ChefImageLibraryScreen({super.key});

  @override
  State<ChefImageLibraryScreen> createState() => _ChefImageLibraryScreenState();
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
            title: const Text('Image Library'),
            actions: [
              IconButton(
                  onPressed: null,
                  icon: Text(selectedImages.length.toString())),
              if (selectedImages.isNotEmpty)
                IconButton(
                  onPressed: () {
                    Navigator.pop(context, selectedImages);
                  },
                  icon: const Icon(Icons.done),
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
                          const SizedBox(height: 20.0),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: searchText,
                                  decoration: const InputDecoration(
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
                              const SizedBox(width: 10.0),
                              IconButton(
                                icon: const Icon(Icons.search),
                                color: Theme.of(context).colorScheme.secondary,
                                onPressed: () {
                                  var searchString = searchText.text != ''
                                      ? searchText.text
                                      : null;
                                  data.fetchImages(searchString: searchString);
                                },
                              )
                            ],
                          ),
                          const SizedBox(height: 10.0),
                          if (data.liabraryImages.isNotEmpty)
                            Expanded(
                              child: GridView.count(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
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
                                          const Center(child:  CircularProgressIndicator()),
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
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
                          if (data.liabraryImages.isEmpty)
                            Center(
                              child: Column(
                                children: const [
                                  SizedBox(height: 40.0),
                                  Text('No images found'),
                                ],
                              ),
                            )
                        ],
                      ),
                    )
                  : const Center(
                      child: CircularProgressIndicator(),
                    );
            },
          )),
    );
  }
}
