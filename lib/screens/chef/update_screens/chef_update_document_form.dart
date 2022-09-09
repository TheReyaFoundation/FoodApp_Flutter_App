import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../../components/big_button.dart';
import '../../../components/show_message.dart';
import '../../../components/upload_box.dart';
import '../../../models/user_model.dart';
import '../../../services/provide_image.dart';
import '../../../services/upload_s3.dart';
import '../../../services/user_account.dart';
import '../../../utilities/constants.dart';
import '../../../utilities/crop_image.dart';
import '../../../utilities/shared_pref/shared_pref_util.dart';

// ignore: must_be_immutable
class ChefUpdateDocumentForm extends StatefulWidget {
  ChefUpdateDocumentForm(
      {super.key, required this.tabController, required this.userData});

  final TabController tabController;
  bool? isCompleted;
  final User userData;

  @override
  State<ChefUpdateDocumentForm> createState() => _ChefUpdateDocumentFormState();
}

class _ChefUpdateDocumentFormState extends State<ChefUpdateDocumentForm> {
  bool _loading = false;
  String _profileImage = '';
  String _profileImageView = '';
  List<String> _videos = [];
  String _document = '';
  String _documentImageToDisplay = '';
  String _documentType = '';
  String _message = '';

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
    ProvideImage provideImage = ProvideImage();
    String? imageUrl = await provideImage.getImageUrl(filePath);
    // // // print(imageUrl);
    setState(() {
      if (imageUrl != null) {
        _profileImageView = imageUrl;
      }
    });
  }

  void showSnackBar({required String text, bool? isError}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: isError == true ? Colors.red : Colors.green,
      content: Container(
          margin: const EdgeInsets.only(bottom: 20.0), child: Text(text)),
    ));
  }

  Future<void> _pickProfileImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    if (croppedFile != null) {
      setState(() => _loading = true);
      String? uploadedImageUrl = await UploadS3()
          .uploadFile(filePicked: croppedFile, productName: 'document');
      String imageKey =
          '${PreferenceUtils.getString('userId')}/document/$uploadedImageUrl';
      if (uploadedImageUrl != null) {
        setState(() {
          _profileImage = imageKey;
          _loading = false;
          showSnackBar(text: 'File uploaded successfully');
        });
        _getFileUrl(imageKey);
      } else {
        setState(() => _loading = false);
        showSnackBar(
            text: 'Something went wrong while uploading', isError: true);
      }
    }
    // } catch (e) {
    //   // // // print(e);
    // }
  }

  Future<void> _pickDocumentImage() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.pickImage(source: ImageSource.gallery);
      CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
      if (croppedFile != null) {
        setState(() => _loading = true);
        //upload document
        String? uploadedImageUrl = await UploadS3()
            .uploadFile(filePicked: croppedFile, productName: 'document');
        String imageKey =
            '${PreferenceUtils.getString('userId')}/document/$uploadedImageUrl';
        setState(() {
          _document = imageKey;
          _loading = false;
        });

        String? documentImageUrl = await ProvideImage().getImageUrl(imageKey);
        setState(() {
          if (documentImageUrl != null) {
            _documentImageToDisplay = documentImageUrl;
          }
        });
      }
    } catch (e) {
      // // // print(e);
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
      Fluttertoast.showToast(
          msg: 'Documents updated successfully!'.tr(),
          backgroundColor: Colors.green,
          toastLength: Toast.LENGTH_LONG);
      Navigator.pop(context, true);
    } else {
      setState(() {
        _loading = false;
        _message = 'Something went wrong, please check the forms & try again';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double pWidth = MediaQuery.of(context).size.width;
    return ModalProgressHUD(
      inAsyncCall: _loading,
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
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
                              child: _profileImageView != ''
                                  ? CachedNetworkImage(
                                      imageUrl: _profileImageView,
                                      fit: BoxFit.cover,
                                      useOldImageOnUrlChange: false,
                                      placeholder: (context, url) => Center(
                                          child:
                                              const CircularProgressIndicator()),
                                      errorWidget: (context, url, error) =>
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
                      'CHANGE PROFILE PHOTO',
                      style: theme.textTheme.bodyText1,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20.0),
              const Divider(height: 5.0),
              const SizedBox(height: 15.0),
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
                          hint: (_documentType == "" || _documentType == '')
                              ? const Text('Select id Type')
                              : Text(_documentType),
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
                                      placeholder: (context, url) => Center(
                                          child:
                                              const CircularProgressIndicator()),
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                                  )
                                : Container()),
                        _documentImageToDisplay != ''
                            ? Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10.0),
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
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
              const SizedBox(height: 30.0),
              // document submit button
              BigButton(
                onPress: saveDocuments,
                pWidth: pWidth,
                text: 'SUBMIT',
              ),
              const SizedBox(height: 15.0),
              ShowMessage(
                message: _message,
                isError: true,
              ),
              const SizedBox(height: 15.0),
            ],
          ),
        ),
      ),
    );
  }
}
