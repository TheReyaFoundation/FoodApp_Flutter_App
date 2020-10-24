import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/big_button.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/upload_s3.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/crop_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

// ignore: must_be_immutable
class ChefUpdateDocumentForm extends StatefulWidget {
  ChefUpdateDocumentForm(
      {@required this.tabController, @required this.userData});

  final TabController tabController;
  bool isCompleted;
  final User userData;

  @override
  _ChefUpdateDocumentFormState createState() => _ChefUpdateDocumentFormState();
}

class _ChefUpdateDocumentFormState extends State<ChefUpdateDocumentForm> {
  bool _loading = false;
  String _profileImage;
  String _profileImageView;
  List<String> _videos = [];

  @override
  void initState() {
    super.initState();
    _profileImage = widget.userData.profileImage;
    _getFileUrl(_profileImage);
    _videos = widget.userData.videos;
  }

  void _getFileUrl(filePath) async {
    if (widget.userData != null) {
      ProvideImage provideImage = ProvideImage();
      String imageUrl = await provideImage.getImageUrl(filePath);
      setState(() {
        _profileImageView = imageUrl;
      });
    }
  }

  void showSnackBar({@required String text, bool isError}) {
    Scaffold.of(context).showSnackBar(SnackBar(
      backgroundColor: isError == true ? Colors.red : Colors.green,
      content:
          Container(margin: EdgeInsets.only(bottom: 20.0), child: Text(text)),
    ));
  }

  Future<void> _pickProfileImage() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.getImage(source: ImageSource.gallery);
      File croppedFile = await CropImage().crop(pickedImage);
      if (croppedFile != null) {
        setState(() => _loading = true);
        String uploadedImageUrl =
            await UploadS3().uploadFile(filePicked: croppedFile);
        if (uploadedImageUrl != null) {
          setState(() {
            _profileImage = uploadedImageUrl;
            _loading = false;
            showSnackBar(text: 'File uploaded successfully');
          });
          _getFileUrl(_profileImage);
        } else {
          setState(() => _loading = false);
          showSnackBar(
              text: 'Something went wrong while uploading', isError: true);
        }
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _pickVideo() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedVideo = await picker.getVideo(
          source: ImageSource.gallery, maxDuration: Duration(minutes: 2));
      if (pickedVideo != null) {
        setState(() {
          _videos.add(pickedVideo.path);
          print(_videos);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Widget _buildGetProfilePic() {
    if (widget.userData.profileImage != '') {
      return Image.network(
        widget.userData.profileImage,
        fit: BoxFit.cover,
      );
    } else {
      return Image.network(
        _profileImage,
        fit: BoxFit.cover,
      );
    }
  }

  final documentsList = ['Aadhar Card', 'Voter Id Card', 'Pan Card', 'Others'];

  @override
  Widget build(BuildContext context) {
    final double pWidth = MediaQuery.of(context).size.width;
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
          width: pWidth,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              //select profile photo
              Container(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 90.0,
                      width: 90.0,
                      decoration: BoxDecoration(
                          color: kUploadBackgroundColor,
                          borderRadius: BorderRadius.circular(100)),
                      child: Stack(
                        children: [
                          Container(
                            height: 90.0,
                            width: 90.0,
                            decoration: BoxDecoration(
                                color: kUploadBackgroundColor,
                                borderRadius: BorderRadius.circular(100)),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: _profileImageView != null
                                  ? CachedNetworkImage(
                                      imageUrl: _profileImageView,
                                      fit: BoxFit.cover,
                                      useOldImageOnUrlChange: false,
                                      placeholder: (context, url) =>
                                          CircularProgressIndicator(),
                                      errorWidget: (context, url, error) =>
                                          Icon(Icons.error),
                                    )
                                  : Container(),
                            ),
                          ),
                          Align(
                            alignment: Alignment.center,
                            child: IconButton(
                              onPressed: _pickProfileImage,
                              icon: Icon(
                                Icons.add,
                                color: kPrimaryColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 15.0),
                    Text(
                      'CHANGE PROFILE PHOTO',
                      style: kPrimaryLabelStyle,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.0),
              Divider(height: 5.0),
              SizedBox(height: 15.0),
              Container(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADD KITCHEN VIDEO',
                      style: kPrimaryLabelStyle,
                    ),
                    Text(
                      'File size should be 5 MB max.',
                      style: kSecondaryLabelStyle,
                    ),
                    SizedBox(height: 10.0),
                    InkWell(onTap: _pickVideo, child: UploadBox(height: 60.0)),
                  ],
                ),
              ),
              SizedBox(height: 20.0),
              Divider(height: 5.0),
              SizedBox(height: 30.0),
              // document submit button
              BigButton(
                onPress: () async {
                  SharedPreferences prefs =
                      await SharedPreferences.getInstance();
                  Map userUpdateDocuments = {
                    'profileImage': _profileImage,
                    'videos': _videos,
                  };
                  prefs.setString(
                      'userUpdateDocuments', jsonEncode(userUpdateDocuments));
                  widget.tabController
                      .animateTo(widget.tabController.index + 1);
                },
                pWidth: pWidth,
                text: 'NEXT',
              )
            ],
          ),
        ),
      ),
    );
  }
}

// class PopUp extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Container();
//   }
// }
