import 'package:flutter/foundation.dart';
import 'package:cricview/models/ImageModel.dart';
import 'package:cricview/models/ImageLibraryModel.dart';
import 'package:cricview/services/provide_image.dart';
import 'package:cricview/services/image_library.dart';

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