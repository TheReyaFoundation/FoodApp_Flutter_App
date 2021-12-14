import 'package:flutter/foundation.dart';
import 'package:foodapp_master/models/ImageModel.dart';
import 'package:foodapp_master/models/ImageLibraryModel.dart';
import 'package:foodapp_master/services/image_library.dart';
import 'package:foodapp_master/services/provide_image.dart';

class LibraryImageProvider extends ChangeNotifier {
  LibraryImageProvider() {
    fetchImages();
  }
  List<ImageModel> _libraryImages;
  bool _isLoading;

  List<ImageModel> get liabraryImages => _libraryImages;
  bool get isLoading => _isLoading;

  void fetchImages({String searchString}) async {
    _libraryImages = [];
    _isLoading = true;
    notifyListeners();
    ImageLibraryModel images =
        await ImageLibrary.fetchImages(searchString: searchString);
    _isLoading = false;
    if (images.res.length > 0) {
      for (var item in images.res) {
        String imageUrl = await ProvideImage().getImageUrl(item.key);
        ImageModel imageData = ImageModel(key: item.key, url: imageUrl);
        _libraryImages.add(imageData);
      }
    }
    notifyListeners();
  }
}
