import 'package:foodapp_master/services/provide_image.dart';

main() async {
  ProvideImage provideImage = ProvideImage();
  String url =
      await provideImage.getImageUrl('image_picker6299979866561660631.jpg');
  print(url);
}
