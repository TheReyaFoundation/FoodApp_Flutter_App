// ignore_for_file: avoid_unnecessary_containers

import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../components/large_button.dart';
import '../../../components/show_message.dart';
import '../../../components/upload_box.dart';
import '../../../services/provide_image.dart';
import '../../../services/upload_s3.dart';
import '../../../utilities/constants.dart';
import '../../../utilities/crop_image.dart';

// ignore: must_be_immutable
class ChefJoinDocumentForm extends StatefulWidget {
  ChefJoinDocumentForm({super.key, required this.tabController});

  final TabController tabController;
  bool? isCompleted;

  @override
  State<ChefJoinDocumentForm> createState() => _ChefJoinDocumentFormState();
}

class _ChefJoinDocumentFormState extends State<ChefJoinDocumentForm> {
  bool _loading = false;
  String _message = '';
  String _profileImage = '';
  String _imageToDisplay = '';
  String _document = '';
  String _documentImageToDisplay = '';
  final List<String> _videos = [];
  String _documentType = '';

  Future<void> _pickProfileImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    if (croppedFile != null) {
      setState(() => _loading = true);
      //upload image
      String? uploadedImageUrl = await UploadS3().uploadFile(
          filePicked: croppedFile, productName: basename(croppedFile.path));
      setState(() {
        if (uploadedImageUrl != null) {
          _profileImage = uploadedImageUrl;
        }
        _loading = false;
      });
      String? profileImageUrl = await ProvideImage().getImageUrl(_profileImage);
      setState(() {
        if (profileImageUrl != null) {
          _imageToDisplay = profileImageUrl;
        }
      });
    }
    // } catch (e) {
    //   // // // print(e);
    // }
  }

  Future<void> _pickDocumentImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    if (croppedFile != null) {
      setState(() => _loading = true);
      //upload document
      String? uploadedImageUrl = await UploadS3().uploadFile(
          filePicked: croppedFile, productName: basename(croppedFile.path));
      setState(() {
        if (uploadedImageUrl != null) {
          _document = uploadedImageUrl;
        }
        _loading = false;
      });
      String? documentImageUrl = await ProvideImage().getImageUrl(_document);
      setState(() {
        if (documentImageUrl != null)
          _documentImageToDisplay = documentImageUrl;
      });
    }
    // } catch (e) {
    //   // // // print(e);
    // }
  }

  Future<void> _pickVideo() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedVideo = await picker.pickVideo(
          source: ImageSource.gallery, maxDuration: const Duration(minutes: 2));
      if (pickedVideo != null) {
        setState(() {
          _videos.add(pickedVideo.path);
        });
      }
    } catch (e) {
      // // // print(e);
    }
  }

  final documentsList = ['Aadhar Card', 'Voter Id Card', 'Pan Card', 'Others'];

  // void _saveDocuments() async {
  //   if (_documentType != null) {
  //     if (_document != null) {
  //       SharedPreferences prefs = await SharedPreferences.getInstance();
  //       Map userJoinDocumentsData = {
  //         'profileImage': _profileImage,
  //         'documentType': _documentType,
  //         'document': _document,
  //         'videos': _videos,
  //       };
  //       prefs.setString(
  //           'userJoinDocumentsData', jsonEncode(userJoinDocumentsData));
  //       widget.tabController.animateTo(widget.tabController.index + 1);
  //     } else {
  //       setState(() {
  //         _message = 'Please upload a document';
  //       });
  //     }
  //   } else {
  //     setState(() {
  //       _message = 'Please select a document type';
  //     });
  //   }
  // }
  void _saveDocuments() async {
    if (_documentType != '') {
      if (_document != '') {
        saveAndNext();
      } else {
        setState(() {
          _message = 'Please upload a document';
        });
      }
    } else {
      setState(() {
        _message = 'Please select a document type';
      });
    }
  }

  void skip() async {
    saveAndNext();
  }

  void saveAndNext() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    Map userJoinDocumentsData = {
      'profileImage': _profileImage,
      'documentType': _documentType,
      'document': _document,
      'videos': _videos,
    };
    prefs.setString('userJoinDocumentsData', jsonEncode(userJoinDocumentsData));
    widget.tabController.animateTo(widget.tabController.index + 1);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double pWidth = MediaQuery.of(context).size.width;
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 20.0),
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
                                    child: _imageToDisplay != ''
                                        ? CachedNetworkImage(
                                            imageUrl: _imageToDisplay,
                                            fit: BoxFit.cover,
                                            useOldImageOnUrlChange: false,
                                            placeholder: (context, url) => const Center(
                                                child:
                                                    CircularProgressIndicator()),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          )
                                        : Container(),
                                  ),
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: IconButton(
                                    onPressed: _pickProfileImage,
                                    icon: const Icon(
                                      Icons.add,
                                      color: kChefPrimaryColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15.0),
                          Text(
                            'ADD PROFILE PHOTO',
                            style: theme.textTheme.bodyText1,
                          ).tr(),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    const Divider(height: 5.0),
                    const SizedBox(height: 15.0),
                    //upload image
                    Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADD DOCUMENT',
                            style: theme.textTheme.bodyText1,
                          ).tr(),
                          Text(
                            'Make sure your id proof should not be blurred',
                            style: theme.textTheme.headline3!
                                .copyWith(color: kLightColor),
                          ).tr(),
                          const SizedBox(height: 10.0),
                          Column(
                            children: [
                              DropdownButtonFormField(
                                hint: const Text('Select Id Type'),
                                value: _documentType,
                                onChanged: (value) {
                                  setState(() {
                                    _documentType = value.toString();
                                    _message = '';
                                  });
                                  // // // print(_documentType);
                                },
                                items: documentsList.map((String value) {
                                  return DropdownMenuItem(
                                    value: value,
                                    child: Text(value),
                                  );
                                }).toList(),
                              ),
                              const SizedBox(height: 10.0),
                              InkWell(
                                  onTap: () {},
                                  child: _documentImageToDisplay != ''
                                      ? SizedBox(
                                          width: double.infinity,
                                          child: CachedNetworkImage(
                                            imageUrl: _documentImageToDisplay,
                                            useOldImageOnUrlChange: false,
                                            placeholder: (context, url) => const Center(
                                                child:
                                                    CircularProgressIndicator()),
                                            errorWidget:
                                                (context, url, error) =>
                                                    const Icon(Icons.error),
                                          ),
                                        )
                                      : Container()),
                              _document != ''
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 10.0),
                                      child: InkWell(
                                        onTap: () {
                                          setState(() {
                                            _document = '';
                                            _documentImageToDisplay = '';
                                          });
                                        },
                                        child: Text(
                                          'CLEAR',
                                          style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: theme.primaryColor),
                                        ).tr(),
                                      ),
                                    )
                                  : const SizedBox.shrink(),
                              const SizedBox(height: 10.0),
                            ],
                          ),
                          InkWell(
                            onTap: _pickDocumentImage,
                            child: const UploadBox(height: 60.0),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    const Divider(height: 5.0),
                    const SizedBox(height: 15.0),
                    //add kitchen video
                    Container(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ADD KITCHEN VIDEO',
                            style: theme.textTheme.bodyText1,
                          ).tr(),
                          Text(
                            'File size should be 5 MB max.',
                            style: theme.textTheme.headline3!
                                .copyWith(color: kLightColor),
                          ).tr(),
                          const SizedBox(height: 10.0),
                          InkWell(
                              onTap: _pickVideo,
                              child: const UploadBox(height: 60.0)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20.0),
                    const Divider(height: 5.0),
                    const SizedBox(height: 15.0),
                    ShowMessage(
                      message: _message,
                      isError: true,
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 5.0),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                LargeButton(
                  onPressed: _saveDocuments,
                  text: 'NEXT',
                ),
                const SizedBox(width: 5.0),
                TextButton(onPressed: skip, child: const Text('SKIP'))
              ],
            ),
          ),
          const SizedBox(height: 15.0),
        ],
      ),
    );
  }
}

class PopUp extends StatelessWidget {
  const PopUp({super.key});

  @override
  Widget build(BuildContext context) {
    return Container();
  }
}
