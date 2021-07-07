import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cricview/screens/cricview/TalentHunt/custom_text_field.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/components/upload_box.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cricview/services/upload_s3.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cricview/utilities/model_progress_hud.dart';
import 'package:cricview/components/button_list_tile.dart';
import 'package:cricview/components/large_button.dart';
import 'package:cricview/components/show_message.dart';
import 'package:cricview/services/talent_hunt_service.dart';
import 'package:cricview/models/talent_hunt_model.dart';
import 'package:cricview/screens/cricview/index.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cricview/utilities/input_decoration_style.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class TalentHuntIndex extends StatefulWidget {
  static final id = "/talent_hunt";

  @override
  _TalentHuntIndexState createState() => _TalentHuntIndexState();
}

class _TalentHuntIndexState extends State<TalentHuntIndex> {
  List<String> _listOfCategory = ["OnField", "Online"];
  List<String> _listOfSkills = [
    "Batting",
    "Bowling",
    "WicketKeeper",
    "All-Rounder"
  ];
  List<String> listOfTopImages = [
    "carousel1.png",
    "carousel2.png",
    "carousel3.png"
  ];

  String fullName;
  String email;
  String aadharId;
  String roleModelInCricket;
  String mobileNo;
  String age;
  String cityName;
  String tShirtSize;
  String skills = "Batting";
  String type = "OnField";
  List<String> _imagesForDisplay = [];
  List<String> _imagesList = [];
  bool _loading = false;
  final addVideomKey = GlobalKey<FormState>();
  String _message = "";
  int _current = 0;

  final FirebaseAnalytics analytics = FirebaseAnalytics();

  @override
  void initState() {
    analytics.setCurrentScreen(screenName: "talent_hunt_screen");
    super.initState();
  }

  //show bottom sheet for image upload option, gallery / Camera
  void _showUploadVideoOptions(ThemeData theme) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          color: Color(0xff737373),
          child: Container(
            height: 210.0,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: EdgeInsets.only(left: 20.0),
                  width: double.infinity,
                  height: 50.0,
                  decoration: BoxDecoration(
                    color: Color(0xff2b5075),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'UPLOAD VIDEO',
                      style: theme.textTheme.bodyText1
                          .copyWith(color: Colors.white),
                    ).tr(),
                  ),
                ),
                SizedBox(height: 10.0),
                ButtonListTile(
                  icon: Icons.insert_photo,
                  text: 'Gallery'.tr(),
                  onPressed: () {
                    _pickVideo(ImageSource.gallery);
                  },
                ),
                ButtonListTile(
                  icon: Icons.camera_alt,
                  text: 'Camera'.tr(),
                  onPressed: () {
                    _pickVideo(ImageSource.camera);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    SizeConfig().init(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        iconTheme: IconThemeData(
          color: Colors.black,
        ),
        title: Column(
          children: [
            Text(
              "Talent Hunt Registration",
              style: TextStyle(
                  color: Colors.black,
                  fontSize: SizeConfig.blockSizeVertical * 3),
            ),
            Text(
              "Please fill the form below",
              style: TextStyle(
                  fontSize: SizeConfig.blockSizeVertical * 2,
                  color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Column(
                children: <Widget>[
                  CarouselSlider(
                    options: CarouselOptions(
                        height: SizeConfig.blockSizeVertical * 30,
                        aspectRatio: 16 / 9,
                        viewportFraction: 1,
                        initialPage: 0,
                        autoPlay: true,
                        autoPlayInterval: Duration(seconds: 5),
                        autoPlayAnimationDuration: Duration(seconds: 1),
                        autoPlayCurve: Curves.fastOutSlowIn,
                        enlargeCenterPage: true,
                        onPageChanged: (index, reason) {
                          setState(() {
                            _current = index;
                          });
                        }),
                    items: listOfTopImages.map((i) {
                      return Builder(
                        builder: (BuildContext context) {
                          if (i == "score_card") {
                            return Container(
                              color: Colors.white,
                              height: SizeConfig.blockSizeVertical * 30,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: SizeConfig.blockSizeVertical * 25,
                                      // margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                                      decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.only(
                                              topRight: Radius.circular(12),
                                              topLeft: Radius.circular(12))),
                                      child: Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceEvenly,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Container(
                                              child: Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    "India",
                                                    style: TextStyle(
                                                        color: Colors.black),
                                                  ),
                                                  SizedBox(
                                                    height: SizeConfig
                                                            .blockSizeVertical *
                                                        1,
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      CircleAvatar(
                                                        radius: 45,
                                                      ),
                                                      SizedBox(
                                                        width: SizeConfig
                                                                .blockSizeHorizontal *
                                                            2,
                                                      ),
                                                      Column(children: [
                                                        Text(
                                                          "126/5",
                                                          style: TextStyle(
                                                              color:
                                                                  Colors.black,
                                                              fontSize: SizeConfig
                                                                      .blockSizeVertical *
                                                                  2.7),
                                                        ),
                                                        Text(
                                                          "(34.1)",
                                                          style: TextStyle(
                                                              // fontSize: SizeConfig.blockSizeVertical * 2.7
                                                              ),
                                                        )
                                                      ])
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              width: 1,
                                              height:
                                                  SizeConfig.blockSizeVertical *
                                                      10,
                                              color: Colors.grey,
                                            ),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Text(
                                                  "Australia",
                                                  style: TextStyle(
                                                      color: Colors.black),
                                                ),
                                                SizedBox(
                                                  height: SizeConfig
                                                          .blockSizeVertical *
                                                      1,
                                                ),
                                                Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  children: [
                                                    Column(children: [
                                                      Text(
                                                        "126/5",
                                                        style: TextStyle(
                                                            color: Colors.black,
                                                            fontSize: SizeConfig
                                                                    .blockSizeVertical *
                                                                2.7),
                                                      ),
                                                      Text(
                                                        "(34.1)",
                                                        style: TextStyle(
                                                            // fontSize: SizeConfig.blockSizeVertical * 2.7
                                                            ),
                                                      )
                                                    ]),
                                                    SizedBox(
                                                      width: SizeConfig
                                                              .blockSizeHorizontal *
                                                          2,
                                                    ),
                                                    CircleAvatar(
                                                      radius: 45,
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    Container(
                                      // margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                                      padding: EdgeInsets.symmetric(
                                          horizontal:
                                              SizeConfig.blockSizeHorizontal *
                                                  5),
                                      height: SizeConfig.blockSizeVertical * 5,
                                      decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          borderRadius: BorderRadius.only(
                                              bottomRight: Radius.circular(12),
                                              bottomLeft: Radius.circular(12))),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          CircleAvatar(
                                            radius:
                                                SizeConfig.blockSizeVertical *
                                                    2,
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                          Container(
                                            height:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            width:
                                                SizeConfig.blockSizeVertical *
                                                    4,
                                            decoration: BoxDecoration(
                                              // borderRadius: BorderRadius.circular(50),
                                              shape: BoxShape.circle,
                                              border: Border.all(
                                                  color: Colors.pink, width: 3),
                                            ),
                                            child: Center(
                                              child: Text("1"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          }
                          return Container(
                            color: Colors.black,
                            width: SizeConfig.blockSizeHorizontal * 100,
                            height: SizeConfig.blockSizeVertical * 30,
                            child: Image.asset(
                              "assets/images/$i",
                              fit: BoxFit.fill,
                            ),
                          );
                        },
                      );
                    }).toList(),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: listOfTopImages.map((i) {
                      int index = listOfTopImages.indexOf(i);
                      return Container(
                        width: 8.0,
                        height: 8.0,
                        margin: EdgeInsets.symmetric(
                            vertical: 10.0, horizontal: 2.0),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _current == index
                              ? Colors.black87
                              : Colors.black26,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              Container(
                margin: EdgeInsets.symmetric(
                    horizontal: SizeConfig.blockSizeHorizontal * 5,
                    vertical: SizeConfig.blockSizeVertical * 2),
                child: Form(
                  key: addVideomKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text("Talent Hunt Registration",
                      //   style: TextStyle(
                      //       color: Colors.black,
                      //       fontSize: SizeConfig.blockSizeVertical * 3
                      //   ),),
                      // Text("Please fill the form below",
                      //   style: TextStyle(
                      //       fontSize: SizeConfig.blockSizeVertical * 2
                      //   ),),

                      // CustomTextField()
                      CustomTextField(
                        hintLabelText: "Full Name",
                        onSaved: (value) {
                          setState(() {
                            fullName = value;
                          });
                        },
                      ),
                      CustomTextField(
                        hintLabelText: "Age",
                        onSaved: (value) {
                          setState(() {
                            age = value;
                          });
                        },
                      ),
                      // CustomTextField(
                      //   hintLabelText: "Mobile Number",
                      //   onSaved: (value){
                      //     setState(() {
                      //       mobileNo = value;
                      //     });
                      //   },
                      // ),
                      TextFormField(
                        style: theme.textTheme.bodyText1,
                        validator: (value) {
                          if (!RegExp(r"^[6-9]\d{9}$").hasMatch(value)) {
                            return 'Please enter a valid Mobile Number'.tr();
                          }
                          return null;
                        },
                        maxLength: 50,
                        decoration: InputStyle.textFieldStyle(
                            labelTextStr: "Mobile Number",
                            hintTextStr: "Mobile Number"),
                        onSaved: (value) {
                          setState(() {
                            mobileNo = value;
                          });
                        },
                      ),
                      // CustomTextField(
                      //   hintLabelText: "Email Address",
                      //   onSaved: (value){
                      //     setState(() {
                      //       email = value;
                      //     });
                      //   },
                      // ),
                      TextFormField(
                        style: theme.textTheme.bodyText1,
                        validator: (value) {
                          if (!RegExp(
                                  r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+")
                              .hasMatch(value)) {
                            return 'Please enter a valid email'.tr();
                          }
                          return null;
                        },
                        maxLength: 50,
                        decoration: InputStyle.textFieldStyle(
                            labelTextStr: "Email Address",
                            hintTextStr: "Email Address"),
                        onSaved: (value) {
                          setState(() {
                            email = value;
                          });
                        },
                      ),
                      CustomTextField(
                        hintLabelText: "Aadhar Id",
                        onSaved: (value) {
                          setState(() {
                            aadharId = value;
                          });
                        },
                      ),
                      CustomTextField(
                        hintLabelText: "T-Shirt Size",
                        onSaved: (value) {
                          setState(() {
                            tShirtSize = value;
                          });
                        },
                      ),
                      CustomTextField(
                        hintLabelText: "City Name",
                        onSaved: (value) {
                          setState(() {
                            cityName = value;
                          });
                        },
                      ),
                      CustomTextField(
                        hintLabelText: "Role Model in Cricket",
                        onSaved: (value) {
                          setState(() {
                            roleModelInCricket = value;
                          });
                        },
                      ),
                      Text(
                        "Choose your Skill Set",
                        style: TextStyle(color: Colors.black),
                      ),
                      _buildDropdownInput(_listOfSkills, skills),
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        "Choose your Trial Type",
                        style: TextStyle(color: Colors.black),
                      ),
                      _buildDropdownInput(_listOfCategory, type),
                      SizedBox(
                        height: 20,
                      ),
                      Text(
                        'UPLOAD YOUR VIDEO',
                        style: theme.textTheme.bodyText1,
                      ).tr(),
                      Text(
                        'Make Sure your id proof should not be blur',
                        style: theme.textTheme.headline3
                            .copyWith(color: Color.fromRGBO(147, 159, 174, 1)),
                      ).tr(),
                      Text(
                        'Do not upload any inappropriate video',
                        style: theme.textTheme.headline3
                            .copyWith(color: Colors.red),
                      ).tr(),
                      SizedBox(height: 20.0),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: _imagesForDisplay != null
                            ? Row(
                                children: List.generate(
                                    _imagesForDisplay.length,
                                    (index) => Stack(
                                          children: [
                                            Container(
                                              margin: EdgeInsets.only(
                                                  bottom: 20.0, right: 5.0),
                                              width: 100.0,
                                              height: 100.0,
                                              child: ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(5.0),
                                                child: CachedNetworkImage(
                                                  imageUrl:
                                                      _imagesForDisplay[index],
                                                  useOldImageOnUrlChange: false,
                                                  fit: BoxFit.cover,
                                                  placeholder: (context, url) =>
                                                      CircularProgressIndicator(),
                                                  errorWidget:
                                                      (context, url, error) =>
                                                          Icon(Icons.error),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              right: -4.0,
                                              top: -9.0,
                                              child: IconButton(
                                                icon: Icon(
                                                  Icons.remove_circle,
                                                  color: Colors.white,
                                                ),
                                                onPressed: () {
                                                  _removeUploadedImage(index);
                                                },
                                              ),
                                            )
                                          ],
                                        )),
                              )
                            : null,
                      ),

                      GestureDetector(
                        onTap: () {
                          _showUploadVideoOptions(theme);
                        },
                        child: UploadBox(
                          height: 80.0,
                        ),
                      ),
                      SizedBox(height: 20.0),
                      Center(
                        child: _buildSubmitButton(),
                      ),
                      SizedBox(height: 20.0),
                      Center(
                        child: ShowMessage(
                          message: _message,
                          isError: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  DropdownButtonFormField _buildDropdownInput(
      List<String> list, String mValue) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      hint: Text(
        'Select From Here'.tr(),
        style: Theme.of(context).textTheme.bodyText1,
      ),
      validator: (value) {
        if (value == null) {
          return 'Please select value from dropdown'.tr();
        }
        return null;
      },
      items: list
          .map((data) => DropdownMenuItem(
              value: data,
              child: Text(
                data ?? '',
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyText1,
              )))
          .toList(),
      value: mValue,
      onChanged: (value) {
        setState(() {
          mValue = value;
        });
      },
      onSaved: (value) {
        setState(() {
          mValue = value;
        });
      },
    );
  }

  void _removeUploadedImage(index) {
    if (_imagesList != null && _imagesList.length > 0) {
      setState(() {
        _imagesList.removeAt(index);
        _imagesForDisplay.removeAt(index);
      });
    }
  }

  //pick gallery image
  Future<void> _pickVideo(ImageSource source) async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedVideo = await picker.getVideo(source: source);
      if (pickedVideo != null) {
        setState(() => _loading = true);
        String uploadedImage =
            await UploadS3().uploadFile(filePicked: pickedVideo);
        setState(() {
          _imagesList.add(uploadedImage);
          _loading = false;
        });
      }
    } catch (e) {
      print(e);
    }
  }

  LargeButton _buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (addVideomKey.currentState.validate()) {
          FocusScope.of(context).unfocus();
          addVideomKey.currentState.save();
          setState(() {
            _loading = true;
          });

          await TalentHuntService.registerForTalentHunt(
              TalentHuntModel.fromJson({
            "name": fullName,
            "age": age,
            "phone": mobileNo,
            "email": email,
            "city": cityName,
            "aadharid": aadharId,
            "tshirtsize": tShirtSize,
            "skills": skills,
            "income": type,
            "profile": {
              "data": "{}",
              "src":
                  "blob:http://localhost:3000/f198a356-8e9d-44e8-99db-19ac77f26600"
            },
            "image":
                "https://wearetesting.s3-ap-south-1.amazonaws.com/1eff5bd7-8056-49d3-91f5-8b91ab988f6f.jpeg-1610872376002.jpeg",
            "orderCreationId": "order_GQJEohcAuuoxOQ",
            "order_id": "order_GQJEohcAuuoxOQ",
            "razorpayPaymentId": "pay_GQJFATxBMblCSH",
            "razorpaySignature":
                "dc475cd0580c59257bdd83f31148d87d4b1719555227e2fbd9808d918b5356a0"
          }));
          setState(() {
            _loading = false;
          });
          showDialog(
              barrierDismissible: false,
              context: context,
              builder: (context) {
                return AlertDialog(
                  title: Text("Congratulations"),
                  content: Text(
                      "You have successfully registered for Talent Hunt Contest."),
                  actions: [
                    FlatButton(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.pushAndRemoveUntil(context,
                            MaterialPageRoute(builder: (BuildContext context) {
                          return CricViewMainScreen();
                        }), (route) => false);
                      },
                      child: Text("OK"),
                    )
                  ],
                );
              });
        } else {
          setState(() {
            _message = 'Please fill the required details';
          });
        }
      },
      text: 'SUBMIT'.tr(),
    );
  }
}
