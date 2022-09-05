import 'package:flutter/foundation.dart';

import '../models/image_library_model.dart';
import '../models/image_model.dart';
import '../services/image_library.dart';
import '../services/provide_image.dart';

class LibraryImageProvider extends ChangeNotifier {
  LibraryImageProvider() {
    fetchImages();
  }
  late List<ImageModel> _libraryImages;
  late bool _isLoading;

  List<ImageModel> get liabraryImages => _libraryImages;
  bool get isLoading => _isLoading;

  void fetchImages({String? searchString}) async {
    _libraryImages = [];
    _isLoading = true;
    notifyListeners();
    ImageLibraryModel? images =
        await ImageLibrary.fetchImages(searchString: searchString);
    _isLoading = false;
    if (images!=null && images.res.isNotEmpty) {
      for (var item in images.res) {
        String? imageUrl = await ProvideImage().getImageUrl(item.key);
        if(imageUrl!=null) {
          ImageModel imageData = ImageModel(key: item.key, url: imageUrl);
          _libraryImages.add(imageData);
        }
      }
    }
    notifyListeners();
  }
}
