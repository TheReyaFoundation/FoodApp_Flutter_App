import 'dart:convert';
import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/components/big_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/upload_s3.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/crop_image.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';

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
  String _document;
  String _documentImageToDisplay;
  String _documentType;
  String _message;

  final documentsList = ['Aadhar Card', 'Voter Id Card', 'Pan Card', 'Others'];

  @override
  void initState() {
    super.initState();
    _profileImage = widget.userData.profileImage;
    _getFileUrl(_profileImage);
    _videos = widget.userData.videos;
    _documentType = widget.userData.documentType;
    _document = widget.userData.document;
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

  Future<void> _pickDocumentImage() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.getImage(source: ImageSource.gallery);
      File croppedFile = await CropImage().crop(pickedImage);
      if (croppedFile != null) {
        setState(() => _loading = true);
        //upload document
        String uploadedImageUrl =
            await UploadS3().uploadFile(filePicked: croppedFile);
        setState(() {
          _document = uploadedImageUrl;
          _loading = false;
        });
        String documentImageUrl = await ProvideImage().getImageUrl(_document);
        setState(() {
          _documentImageToDisplay = documentImageUrl;
        });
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

  void saveDocuments() async {
    if (_document != '') {
      if (_documentType == '') {
        setState(() {
          _message = 'Please select a ID type';
        });
      } else {
        addDocuments();
      }
    } else {
      addDocuments();
    }
  }

  void addDocuments() async {
    setState(() {
      _loading = true;
    });
    Map putBody = {
      'profileImage': _profileImage,
      'documentType': _documentType,
      'document': _document,
      'videos': _videos,
    };
    bool updateDocument = await UserAccount().updateDocuments(putBody);

    if (updateDocument) {
      setState(() {
        _loading = false;
      });
      Toast.show('Documents updated successfully!'.tr(), context,
          backgroundColor: Colors.green, duration: Toast.LENGTH_LONG);
    } else {
      setState(() {
        _loading = false;
        _message = 'Something went wrong, please check the forms & try again';
      });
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
                      'ADD DOCUMENT',
                      style: kPrimaryLabelStyle,
                    ).tr(),
                    Text(
                      'Make sure your id proof should not be blured',
                      style: kSecondaryLabelStyle,
                    ).tr(),
                    SizedBox(height: 10.0),
                    Column(
                      children: [
                        DropdownButtonFormField(
                          hint: Text('Select Id Type'),
                          onChanged: (value) {
                            setState(() {
                              _documentType = value;
                              _message = '';
                            });
                            print(_documentType);
                          },
                          items: documentsList.map((String value) {
                            return DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                        ),
                        SizedBox(height: 10.0),
                        InkWell(
                            onTap: () {},
                            child: _documentImageToDisplay != null
                                ? Container(
                                    width: double.infinity,
                                    child: CachedNetworkImage(
                                      imageUrl: _documentImageToDisplay,
                                      useOldImageOnUrlChange: false,
                                      placeholder: (context, url) =>
                                          CircularProgressIndicator(),
                                      errorWidget: (context, url, error) =>
                                          Icon(Icons.error),
                                    ),
                                  )
                                : Container()),
                        _documentImageToDisplay != null
                            ? Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      _documentImageToDisplay = null;
                                    });
                                  },
                                  child: Text(
                                    'CLEAR',
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: kPrimaryColor),
                                  ).tr(),
                                ),
                              )
                            : SizedBox.shrink(),
                        SizedBox(height: 10.0),
                      ],
                    ),
                    InkWell(
                      onTap: _pickDocumentImage,
                      child: UploadBox(height: 60.0),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15.0),
              // Container(
              //   child: Column(
              //     crossAxisAlignment: CrossAxisAlignment.start,
              //     children: [
              //       Text(
              //         'ADD KITCHEN VIDEO',
              //         style: kPrimaryLabelStyle,
              //       ),
              //       Text(
              //         'File size should be 5 MB max.',
              //         style: kSecondaryLabelStyle,
              //       ),
              //       SizedBox(height: 10.0),
              //       InkWell(onTap: _pickVideo, child: UploadBox(height: 60.0)),
              //     ],
              //   ),
              // ),
              SizedBox(height: 20.0),
              Divider(height: 5.0),
              SizedBox(height: 30.0),
              // document submit button
              BigButton(
                onPress: saveDocuments,
                pWidth: pWidth,
                text: 'SUBMIT',
              ),
              SizedBox(height: 15.0),
              ShowMessage(
                message: _message,
                isError: true,
              ),
              SizedBox(height: 15.0),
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
