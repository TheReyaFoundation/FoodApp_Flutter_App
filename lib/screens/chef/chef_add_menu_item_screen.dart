import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../components/button_list_tile.dart';
import '../../components/large_button.dart';
import '../../components/show_message.dart';
import '../../components/upload_box.dart';
import '../../models/dish_model.dart';
import '../../models/user_model.dart';
import '../../providers/gst_and_commission_provider.dart';
import '../../services/dish.dart';
import '../../services/provide_image.dart';
import '../../services/upload_s3.dart';
import '../../services/user_data.dart';
import '../../utilities/constants.dart';
import '../../utilities/crop_image.dart';
import '../../utilities/input_decoration_style.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';
import 'chef_image_library_screen.dart';

class ChefAddMenuItemScreen extends StatefulWidget {
  const ChefAddMenuItemScreen({super.key});

  @override
  State<ChefAddMenuItemScreen> createState() => _ChefAddMenuItemScreenState();
}

class _ChefAddMenuItemScreenState extends State<ChefAddMenuItemScreen> {
  final _dishNameInput = TextEditingController();
  final _priceInput = TextEditingController();
  final _dishWeightInput = TextEditingController();
  final _descriptionInput = TextEditingController();
  final _deliveryChargeInput = TextEditingController();
  final _deliveryRadiusInput = TextEditingController();

  final _orderCloseDateTimeInput = TextEditingController();
  final _supplyStartDateTimeInput = TextEditingController();
  DateTime _orderCloseDate = DateTime.now();
  DateTime _pickedSupplyStartDate = DateTime.now();
  final _supplyCloseDateTimeInput = TextEditingController();
  final _addDishFormKey = GlobalKey<FormState>();
  User _userData = User(
      phoneNumber: '',
      userType: '',
      pincode: '',
      documentType: '',
      otpValue: '',
      ifscCode: '',
      bankname: '',
      createdAt: DateTime.now(),
      address: '',
      referralCode: '',
      fullName: '',
      email: '',
      country: '',
      accountNumber: '',
      profileImage: '',
      videos: [],
      requestType: '',
      userId: '',
      appId: '',
      userStatus: '',
      document: '',
      type: '',
      street: '',
      addresses: [],
      state: '',
      joinedConsumerIds: [],
      joinedProviderIds: [],
      currency: '',
      banks: [],
      userState: '');
  String _message = '';
  final List<String> _priceTypeList = [
    'Per Unit',
    'Per Serve',
    'Per Piece',
    'Per Plate',
    'Full Plate',
    'Half Plate',
    'Qtr Plate',
    'Per Dozen',
  ];
  final List<String> _unitType = ['gm', 'kg', 'lb', 'ml', 'litre'];
  final List<String> _publish = ['Published', 'Un-Published'];
  bool _loading = false;
  String _dishName = '';
  String _dishPrice = '';
  String _selectedPriceType = 'Per Unit';
  bool _isLocalSelected = false;
  bool _isGlobalSelected = false;
  int _localServeCount = 0;
  int _globalServeCount = 0;
  String _weightInOneServing = '';
  String _selectedUnitType = 'gm';
  String _dishSupplyStartDateTime = '';
  String _dishSupplyCloseDateTime = '';
  String _orderCloseDateTime = '';
  late Address _supplyLocation;
  String _description = '';
  bool _isVeg = true;
  String publishStatus = 'Published';
  String _isHomeDelivery = 'false';
  String _deliveryCharge = '0';
  String _deliveryDistance = '0';

  List<String> _imagesList = [];

  List<String> _imagesForDisplay = [];
  List<DishModel> templates = [];

  var format = DateFormat("h:mma, dd MMMM yyyy");
  //////////
  DateTime selectedOrderCloseTime = DateTime.now();
  DateTime selectedSupplyStartTime = DateTime.now();

  @override
  initState() {
    super.initState();
    _getUserData();
    _getTemplates();
  }

  String selectedUnit = '';

  //fetch saved dishes
  void _getTemplates() async {
    var response = await Dish().dishTemplates();
    if (response != null) {
      for (var dish in response['offeringTemplates']) {
        DishModel dishData = DishModel.fromJson(dish);
        templates.add(dishData);
      }
    }
  }

  //get user data
  void _getUserData() async {
    setState(() => _loading = true);
    String? currentUserPhone = await UserData().getCurrentUserPhone();
    if (currentUserPhone != null) {
      var userDetails =
          await UserData().getChefData(phoneNumber: currentUserPhone);
      if (userDetails != null) {
        setState(() {
          _userData = userDetails.user;
          _loading = false;
        });
      }
    }
  }

  // toggle My clients / local
  void _toggleIsLocal() {
    setState(() {
      if (_isLocalSelected == true) {
        _isLocalSelected = false;
        _localServeCount = 0;
      } else {
        _isLocalSelected = true;
      }
    });
  }

  //toggle all users / global
  void _toggleIsGlobal() {
    setState(() {
      if (_isGlobalSelected == true) {
        _isGlobalSelected = false;
        _globalServeCount = 0;
      } else {
        _isGlobalSelected = true;
      }
    });
  }

  //calculate total item quantity local + global
  int _calculateTotal() {
    // _localServeCount = 0;
    // _globalServeCount = 0;
    return _localServeCount + _globalServeCount;
  }

  //pick gallery image
  Future<void> _pickGalleryImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    // // print("croppedFile $croppedFile");
    if (croppedFile != null) {
      // // print("croppedFile $croppedFile");
      Navigator.pop(context);
      setState(() => _loading = true);
      String? uploadedImage = await UploadS3().uploadFile(
        filePicked: croppedFile,
        productName: _dishNameInput.text,
      );
      String imageKey =
          '${PreferenceUtils.getString('userId')}/${_dishNameInput.text}/$uploadedImage';
      setState(() {
        _imagesList.add(imageKey);
        _loading = false;
      });
      _getImageUrl();
    }
    // } catch (e) {
    //   // // // print(e);
    // }
  }

  //pick image from camera
  Future<void> _pickCameraImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.camera);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    // // print("croppedFile $croppedFile");
    if (croppedFile != null) {
      // // print("croppedFile $croppedFile");
      Navigator.pop(context);
      setState(() => _loading = true);
      String? uploadedImage = await UploadS3().uploadFile(
        filePicked: croppedFile,
        productName: _dishNameInput.text,
      );
      String imageKey =
          '${PreferenceUtils.getString('userId')}/${_dishNameInput.text}/$uploadedImage';
      setState(() {
        _imagesList.add(imageKey);
        _loading = false;
      });
      _getImageUrl();
    }
    // } catch (e) {
    //   // // // print(e);
    // }
  }

  //Remove uploaded image from list
  void _removeUploadedImage(index) {
    if (_imagesList.isNotEmpty) {
      setState(() {
        _imagesList.removeAt(index);
        _imagesForDisplay.removeAt(index);
      });
    }
  }

  //show bottom sheet for image upload option, gallery / Camera
  void _showUploadImageOptions(ThemeData theme) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          color: const Color(0xff737373),
          child: Container(
            height: 250.0,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20.0),
                topRight: Radius.circular(20.0),
              ),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.only(left: 20.0),
                  width: double.infinity,
                  height: 50.0,
                  decoration: const BoxDecoration(
                    color: Color(0xff2b5075),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20.0),
                      topRight: Radius.circular(20.0),
                    ),
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'UPLOAD DISH IMAGES',
                      style: theme.textTheme.bodyText1!
                          .copyWith(color: Colors.white),
                    ).tr(),
                  ),
                ),
                const SizedBox(height: 10.0),
                ButtonListTile(
                  icon: Icons.insert_photo,
                  text: 'Gallery'.tr(),
                  onPressed: _pickGalleryImage,
                ),
                ButtonListTile(
                  icon: Icons.camera_alt,
                  text: 'Camera'.tr(),
                  onPressed: _pickCameraImage,
                ),
                ButtonListTile(
                  icon: Icons.camera_alt,
                  text: 'Image Library'.tr(),
                  onPressed: () async {
                    List<String> selectedLibraryImages = await Navigator.push(
                        context,
                        CupertinoPageRoute(
                          builder: (context) => ChefImageLibraryScreen(),
                        ));
                    setState(() {
                      _imagesList += selectedLibraryImages;
                    });
                    Navigator.pop(context);
                    _getImageUrl();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // this will show all the saved dishes where user can pre fill
  DropdownButtonFormField<String> _buildDishTemplateDropDown(ThemeData theme) {
    return DropdownButtonFormField(
      isExpanded: true,
      hint: Text(
        'Saved Dishes',
        style: theme.textTheme.bodyText1,
      ),
      onChanged: (value) {},
      items: templates.map((DishModel dish) {
        return DropdownMenuItem<String>(
          value: dish.productName,
          onTap: () {
            _dataPreFill(dish);
          },
          child: Text(
            dish.productName,
            style: theme.textTheme.bodyText1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  TextFormField _buildDishNameInput(ThemeData theme) {
    return TextFormField(
      controller: _dishNameInput,
      style: theme.textTheme.bodyText1,
      maxLength: 50,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter the dish name';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Dish Name'.tr(),
        labelTextStr: 'Dish Name'.tr(),
      ),
      onChanged: (value) {
        setState(() {
          _dishName = value;
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _dishName = value;
          });
        }
      },
    );
  }

  TextFormField _buildDishPriceInput(ThemeData theme) {
    return TextFormField(
      controller: _priceInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter the dish amount';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: 'Dish Price'.tr(),
          labelTextStr: 'Dish Price'.tr(),
          prefixText: '${_userData.currency} '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          _dishPrice = value;
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _dishPrice = value;
          });
        }
      },
    );
  }

  DropdownButtonFormField<String> _buildPriceTypeDropDownInput(
      ThemeData theme) {
    return DropdownButtonFormField(
      value: _selectedPriceType,
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedPriceType = value;
          });
        }
      },
      items: _priceTypeList.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: theme.textTheme.bodyText1,
          ),
        );
      }).toList(),
      decoration: InputStyle.textFieldStyle(hintTextStr: 'Price Type'.tr()),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _selectedPriceType = value;
          });
        }
      },
    );
  }

  TextFormField _buildLocalServeInput() {
    return TextFormField(
      onTap: () {
        setState(() {
          if (_isLocalSelected == false) {
            _isLocalSelected = true;
          }
        });
      },
      validator: (value) {
        if (value != null) {
          if (_isLocalSelected == true) {
            if (value.isEmpty || value == '0') {
              return 'Required';
            }
          }
        }
        return null;
      },
      decoration: const InputDecoration(
          filled: true, border: InputBorder.none, hintText: '0'),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        // // print("_localServeCount $_localServeCount");
        setState(() {
          _isLocalSelected = true;
          _localServeCount = int.tryParse(value) ?? 0;
        });
      },
      onSaved: (value) {
        setState(() {
          // // print("_localServeCount $_localServeCount");
          if (value != null) {
            _localServeCount = int.tryParse(value) ?? 0;
          }
        });
      },
    );
  }

  TextFormField _buildGlobalServeInput() {
    return TextFormField(
      onTap: () {
        setState(() {
          if (_isGlobalSelected == false) {
            _isGlobalSelected = true;
          }
        });
      },
      validator: (value) {
        if (value != null) {
          if (_isGlobalSelected == true) {
            if (value.isEmpty || value == '0') {
              return 'Required';
            }
          }
        }
        return null;
      },
      decoration: const InputDecoration(
        filled: true,
        border: InputBorder.none,
        hintText: '0',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          _isGlobalSelected = true;
          _globalServeCount = int.tryParse(value) ?? 0;
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _globalServeCount = int.tryParse(value) ?? 0;
          });
        }
      },
    );
  }

  TextFormField _buildIn1ServingInput(ThemeData theme) {
    return TextFormField(
      controller: _dishWeightInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter serving weight';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Weight'.tr(),
        labelTextStr: 'Weight'.tr(),
      ),
      keyboardType: TextInputType.number,
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _weightInOneServing = value;
          });
        }
      },
    );
  }

  DropdownButtonFormField<String> _buildUnitTypeDropdownInput(ThemeData theme) {
    return DropdownButtonFormField(
      hint: Text(
        'Select unit'.tr(),
        style: theme.textTheme.bodyText1,
      ),
      value: _selectedUnitType,
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedUnitType = value;
          });
        }
      },
      items: _unitType.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: theme.textTheme.bodyText1,
          ),
        );
      }).toList(),
      decoration: InputStyle.textFieldStyle(),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _selectedUnitType = value;
          });
        }
      },
    );
  }

  TextFormField _buildOrderCloseDateTime(
      BuildContext context, ThemeData theme) {
    return TextFormField(
      controller: _orderCloseDateTimeInput,
      readOnly: true,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please select order close date & time';
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Order Close Date & Time'.tr(),
          labelText: 'Order Close Date & Time'.tr(),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _supplyStartDateTimeInput.clear();
                _supplyCloseDateTimeInput.clear();
              });
              DateTime today = DateTime.now();
              DatePicker.showDatePicker(context,
                  showTitleActions: true,
                  minTime: DateTime.now().add(const Duration(minutes: 45)),
                  maxTime: DateTime(today.year, today.month, today.day + 5),
                  onChanged: (date) {}, onConfirm: (date) {
                String pickedDate = DateFormat("d MMMM y").format(date);
                setState(() {
                  _orderCloseDate = DateTime(date.year, date.month, date.day,
                      date.hour, date.minute, 0);
                });

                DatePicker.showTime12hPicker(context,
                    currentTime: DateTime.now()
                        .add(const Duration(minutes: 30)), onConfirm: (time) {
                  String pickedTime = DateFormat("h:mma").format(time);
                  setState(() {
                    DateTime selectedTime = DateTime(
                        _orderCloseDate.year,
                        _orderCloseDate.month,
                        _orderCloseDate.day,
                        time.hour,
                        time.minute,
                        0);
                    DateTime now = DateTime.now();
                    DateTime currentTime = DateTime(
                        now.year, now.month, now.day, now.hour, now.minute, 0);
                    if (selectedTime.compareTo(currentTime) >= 0) {
                      _orderCloseDateTimeInput.text =
                          '$pickedTime, $pickedDate';
                      selectedOrderCloseTime =
                          format.parse('$pickedTime, $pickedDate');
                    } else {
                      Fluttertoast.showToast(
                          msg: 'Please select valid time',
                          toastLength: Toast.LENGTH_LONG);
                    }
                  });
                });
              }, currentTime: DateTime.now(), locale: LocaleType.en);
            },
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
          )),
      onTap: () {
        setState(() {
          _supplyStartDateTimeInput.clear();
          _supplyCloseDateTimeInput.clear();
        });
        DateTime today = DateTime.now();
        DatePicker.showDatePicker(context,
            showTitleActions: true,
            minTime: DateTime.now().add(const Duration(minutes: 45)),
            maxTime: DateTime(today.year, today.month, today.day + 5),
            onChanged: (date) {}, onConfirm: (date) {
          String pickedDate = DateFormat("d MMMM y").format(date);
          setState(() {
            _orderCloseDate = DateTime(
                date.year, date.month, date.day, date.hour, date.minute, 0);
          });

          DatePicker.showTime12hPicker(context,
              currentTime: DateTime.now().add(const Duration(minutes: 30)),
              onConfirm: (time) {
            String pickedTime = DateFormat("h:mma").format(time);
            setState(() {
              DateTime selectedTime = DateTime(
                  _orderCloseDate.year,
                  _orderCloseDate.month,
                  _orderCloseDate.day,
                  time.hour,
                  time.minute,
                  0);
              DateTime now = DateTime.now();
              DateTime currentTime = DateTime(
                  now.year, now.month, now.day, now.hour, now.minute, 0);
              if (selectedTime.compareTo(currentTime) >= 0) {
                _orderCloseDateTimeInput.text = '$pickedTime, $pickedDate';
                selectedOrderCloseTime =
                    format.parse('$pickedTime, $pickedDate');
              } else {
                Fluttertoast.showToast(
                    msg: 'Please select valid time',
                    toastLength: Toast.LENGTH_LONG);
              }
            });
          });
        }, currentTime: DateTime.now(), locale: LocaleType.en);
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _orderCloseDateTime = value;
          });
        }
      },
    );
  }

  TextFormField _buildDishSupplyStartDateTime(
      BuildContext context, ThemeData theme) {
    return TextFormField(
      controller: _supplyStartDateTimeInput,
      readOnly: true,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please select supply start date & time';
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Dish Supply Start Date & Time'.tr(),
          label: const Text('Dish Supply Start Date & Time'),
          suffixIcon: IconButton(
            onPressed: () {
              setState(() {
                _supplyCloseDateTimeInput.clear();
              });
              if (_orderCloseDate != null) {
                DateTime today = DateTime.now();
                DatePicker.showDatePicker(context,
                    showTitleActions: true,
                    minTime: _orderCloseDate,
                    maxTime: DateTime(today.year, today.month, today.day + 5),
                    onChanged: (date) {}, onConfirm: (date) {
                  String pickedDate = DateFormat("d MMMM y").format(date);
                  setState(() {
                    _pickedSupplyStartDate = date;
                  });

                  DatePicker.showTime12hPicker(context,
                      currentTime: selectedOrderCloseTime
                          .add(const Duration(minutes: 45)), onConfirm: (time) {
                    String pickedTime = DateFormat("h:mma").format(time);
                    setState(() {
                      selectedSupplyStartTime =
                          format.parse('$pickedTime, $pickedDate');
                      if (selectedSupplyStartTime
                              .difference(selectedOrderCloseTime) >=
                          const Duration(minutes: 45)) {
                        _supplyStartDateTimeInput.text =
                            '$pickedTime, $pickedDate';
                      } else {
                        Fluttertoast.showToast(
                            msg:
                                'Minimum time gap is 45 mins, Please choose again',
                            toastLength: Toast.LENGTH_LONG);
                      }
                    });
                  });
                }, locale: LocaleType.en);
              } else {
                Fluttertoast.showToast(
                    msg: "Please select order close date & time".tr(),
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.BOTTOM);
              }
            },
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
          )),
      onTap: () {
        setState(() {
          _supplyCloseDateTimeInput.clear();
        });
        if (_orderCloseDate != null) {
          DateTime today = DateTime.now();
          DatePicker.showDatePicker(context,
              showTitleActions: true,
              minTime: _orderCloseDate,
              maxTime: DateTime(today.year, today.month, today.day + 5),
              onChanged: (date) {}, onConfirm: (date) {
            String pickedDate = DateFormat("d MMMM y").format(date);
            setState(() {
              _pickedSupplyStartDate = date;
            });

            DatePicker.showTime12hPicker(context,
                currentTime: selectedOrderCloseTime
                    .add(const Duration(minutes: 45)), onConfirm: (time) {
              String pickedTime = DateFormat("h:mma").format(time);
              setState(() {
                selectedSupplyStartTime =
                    format.parse('$pickedTime, $pickedDate');
                if (selectedSupplyStartTime
                        .difference(selectedOrderCloseTime) >=
                    const Duration(minutes: 45)) {
                  _supplyStartDateTimeInput.text = '$pickedTime, $pickedDate';
                } else {
                  Fluttertoast.showToast(
                      msg: 'Minimum time gap is 45 mins, Please choose again',
                      toastLength: Toast.LENGTH_LONG);
                }
              });
            });
          }, locale: LocaleType.en);
        } else {
          Fluttertoast.showToast(
              msg: "Please select order close date & time".tr(),
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM);
        }
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _dishSupplyStartDateTime = value;
          });
        }
      },
    );
  }

  TextFormField _buildDishSupplyCloseDateTime(
      BuildContext context, ThemeData theme) {
    return TextFormField(
      controller: _supplyCloseDateTimeInput,
      readOnly: true,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please select supply close date & time';
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Dish Supply Close Date & Time'.tr(),
          label: const Text('Dish Supply Close Date & Time').tr(),
          suffixIcon: IconButton(
            onPressed: () {
              if (_pickedSupplyStartDate != null) {
                DatePicker.showDatePicker(context,
                    showTitleActions: true,
                    minTime: _pickedSupplyStartDate,
                    maxTime: DateTime(
                        _pickedSupplyStartDate.year,
                        _pickedSupplyStartDate.month,
                        _pickedSupplyStartDate.day + 5),
                    onChanged: (date) {}, onConfirm: (date) {
                  String pickedDate = DateFormat("d MMMM y").format(date);

                  DatePicker.showTime12hPicker(context,
                      currentTime: selectedSupplyStartTime
                          .add(const Duration(minutes: 45)), onConfirm: (time) {
                    String pickedTime = DateFormat("h:mma").format(time);
                    setState(() {
                      if (format
                              .parse('$pickedTime, $pickedDate')
                              .difference(selectedSupplyStartTime) >=
                          const Duration(minutes: 45)) {
                        _supplyCloseDateTimeInput.text =
                            '$pickedTime, $pickedDate';
                      } else {
                        Fluttertoast.showToast(
                            msg:
                                'Minimum time gap is 45 mins, Please choose again',
                            toastLength: Toast.LENGTH_LONG);
                      }
                    });
                  });
                }, currentTime: DateTime.now(), locale: LocaleType.en);
              } else {
                Fluttertoast.showToast(
                    msg: "Please select order supply start time".tr(),
                    toastLength: Toast.LENGTH_LONG,
                    gravity: ToastGravity.BOTTOM);
              }
            },
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
          )),
      onTap: () {
        if (_pickedSupplyStartDate != null) {
          DatePicker.showDatePicker(context,
              showTitleActions: true,
              minTime: _pickedSupplyStartDate,
              maxTime: DateTime(_pickedSupplyStartDate.year,
                  _pickedSupplyStartDate.month, _pickedSupplyStartDate.day + 5),
              onChanged: (date) {}, onConfirm: (date) {
            String pickedDate = DateFormat("d MMMM y").format(date);

            DatePicker.showTime12hPicker(context,
                currentTime: selectedSupplyStartTime
                    .add(const Duration(minutes: 45)), onConfirm: (time) {
              String pickedTime = DateFormat("h:mma").format(time);
              setState(() {
                if (format
                        .parse('$pickedTime, $pickedDate')
                        .difference(selectedSupplyStartTime) >=
                    const Duration(minutes: 45)) {
                  _supplyCloseDateTimeInput.text = '$pickedTime, $pickedDate';
                } else {
                  Fluttertoast.showToast(
                      msg: 'Minimum time gap is 45 mins, Please choose again',
                      toastLength: Toast.LENGTH_LONG);
                }
              });
            });
          }, currentTime: DateTime.now(), locale: LocaleType.en);
        } else {
          Fluttertoast.showToast(
              msg: "Please select order supply start time".tr(),
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM);
        }
      },
      onSaved: (value) {
        setState(() {
          _dishSupplyCloseDateTime = value!;
        });
      },
    );
  }

  DropdownButtonFormField _buildSupplyLocationDropdownInput(
      Size screenSize, ThemeData theme) {
    return DropdownButtonFormField<Address>(
      isExpanded: true,
      hint: Text(
        'Select unit'.tr(),
        style: theme.textTheme.bodyText1,
      ),
      validator: (value) {
        if (value == null) {
          return 'Please select pickup location'.tr();
        }
        return null;
      },
      items: _userData != null
          ? _userData.addresses
              .map((Address data) => DropdownMenuItem(
                  value: data,
                  child: Text(
                    data.address,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyText1,
                  )))
              .toList()
          : null,
      value: (_userData != null && _userData.addresses.isNotEmpty
          ? _userData.addresses[0]
          : null),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _supplyLocation = value;
          });
        }
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _supplyLocation = value;
          });
        }
      },
    );
  }

  TextFormField _buildDescriptionInput(ThemeData theme) {
    int maxLine = 11;
    return TextFormField(
      controller: _descriptionInput,
      maxLines: maxLine,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter a dish description';
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr:
            'Ex: Contains 3-4 Pcs of fresh Chicken marinated in a mixture of freshly ground spices. Made with best quality Long Grain rice, slow cooked in a sealed handi.\n\nSpice Level- Medium \n\nServes- 1 to 2 \n\nServed with - Raita & Salan'
                .tr(),
        labelTextStr: 'Description'.tr(),
      ),
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _description = value;
          });
        }
      },
    );
  }

  Row _buildVegNonVegToggle() {
    return Row(
      children: [
        IconButton(
          onPressed: () {
            setState(() {
              _isVeg = true;
            });
          },
          icon: Icon(
            Icons.check_circle,
            color: _isVeg ? kChefPrimaryColor : Colors.black45,
          ),
        ),
        const SizedBox(height: 10.0),
        const Text('Veg').tr(),
        const Spacer(),
        IconButton(
          onPressed: () {
            setState(() {
              _isVeg = false;
            });
          },
          icon: Icon(
            Icons.check_circle,
            color: _isVeg ? Colors.black45 : kChefPrimaryColor,
          ),
        ),
        const SizedBox(height: 10.0),
        const Text('Non Veg').tr()
      ],
    );
  }

  Widget _buildHomeDeliveryCheckBox(ThemeData theme) {
    return Row(
      children: [
        Text(
          'Is home delivery available?'.toUpperCase(),
          style: theme.textTheme.bodyText1,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 5.0),
          child: Checkbox(
            value: _isHomeDelivery == 'false' ? false : true,
            activeColor: theme.primaryColor,
            onChanged: (value) {
              setState(() {
                _isHomeDelivery = value.toString();
              });
            },
          ),
        ),
      ],
    );
  }

  TextFormField _buildDeliveryPriceInput(ThemeData theme) {
    return TextFormField(
      controller: _deliveryChargeInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter delivery charge'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: '0'.tr(),
          labelTextStr: 'Delivery Charge'.tr(),
          prefixText: '${_userData.currency} '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _deliveryCharge = value;
          });
        }
      },
    );
  }

  TextFormField _buildDeliveryRadiusInput(ThemeData theme) {
    return TextFormField(
      controller: _deliveryRadiusInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter delivery distance'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: '0'.tr(),
          labelTextStr: 'Up to Distance'.tr(),
          prefixText: 'KM '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _deliveryDistance = value;
          });
        }
      },
    );
  }

  //this the main post body which will be sent
  Future<Map> _postBody({isLocal, isGlobal}) async {
    String servingArea = '';
    int servingCount = 0;
    if (isLocal == true) {
      servingArea = 'local';
      servingCount = _localServeCount;
    } else if (isGlobal == true) {
      servingArea = 'global';
      servingCount = _globalServeCount;
    }
    double dishPriceWithCommission = ((double.parse(_dishPrice) *
                context.read<GstAndCommissionProvider>().commission) /
            100) +
        double.parse(_dishPrice);
    Map postBody = {
      'userId': PreferenceUtils.getString('userId'),
      'phoneNumber': PreferenceUtils.getString('userPhone'),
      'productName': _dishName,
      'price': _dishPrice,
      'currency': _userData.currency,
      'priceWithCommission': dishPriceWithCommission.toString(),
      'dishPriceType': _selectedPriceType,
      'servingArea': servingArea,
      'servingCount': servingCount,
      'dishWeight': _weightInOneServing,
      'unitType': _selectedUnitType,
      'orderCloseDateTime': _orderCloseDateTime,
      'dishSupplyStartDateTime': _dishSupplyStartDateTime,
      'dishSupplyCloseDateTime': _dishSupplyCloseDateTime,
      'pickUpLocationId': _supplyLocation.addressId.toString(),
      'supplyLocation': _supplyLocation.address.toString(),
      'description': _description,
      'foodType': _isVeg ? 'veg' : 'non-veg',
      'images': _imagesList,
      'pickupLocation': {
        'Lat': _supplyLocation.pickupLocation.lat,
        'Long': _supplyLocation.pickupLocation.long,
      },
      'isHomeDelivery': _isHomeDelivery,
      'deliveryCharge': _deliveryCharge,
      'deliveryDistance': _deliveryDistance,
      'publishStatus': publishStatus,
      'createdAt': DateTime.now().toString(),
    };
    return postBody;
  }

  DropdownButtonFormField _buildPublishDropdownInput(ThemeData theme) {
    return DropdownButtonFormField<String>(
      validator: (value) {
        if (value == null) {
          return 'Please select pickup location';
        }
        return null;
      },
      items: _publish
          .map(
            (String data) => DropdownMenuItem(
              value: data.tr(),
              child: Text(
                data == 'Published'
                    ? 'Activate My Dish'.tr()
                    : 'Save My Dish'.tr(),
                style: theme.textTheme.bodyText1,
              ),
            ),
          )
          .toList(),
      value: publishStatus,
      onChanged: (value) {
        if (value != null) {
          setState(() {
            publishStatus = value;
          });
        }
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            publishStatus = value;
          });
        }
      },
    );
  }

  LargeButton _buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_addDishFormKey.currentState!.validate()) {
          FocusScope.of(context).unfocus();
          _addDishFormKey.currentState?.save();

          if (!_isLocalSelected && !_isGlobalSelected) {
            setState(() {
              _message =
                  'Please enter My Client or All Users serving count or both';
            });
          } else {
            _addDishFormKey.currentState?.save();

            if (_userData.userStatus == 'InActive' &&
                publishStatus == 'Published') {
              Fluttertoast.showToast(
                  msg: 'Your account is pending for approval'.tr(),
                  toastLength: Toast.LENGTH_LONG,
                  gravity: ToastGravity.BOTTOM);
            } else {
              List<DishModel> addedDishes = [];

              if (_isLocalSelected) {
                Map postBody = await _postBody(isLocal: true);
                setState(() => _loading = true);
                DishModel? newDish = await Dish().addDish(postBody: postBody);
                if (newDish != null) {
                  addedDishes.add(newDish);
                  setState(() {
                    _loading = false;
                    _message = '';
                  });
                } else {
                  setState(() => _loading = false);
                  // // // print('Something went wrong');
                }
              }
              if (_isGlobalSelected) {
                Map postBody = await _postBody(isGlobal: true);
                setState(() => _loading = true);
                DishModel? newDish = await Dish().addDish(postBody: postBody);
                if (newDish != null) {
                  addedDishes.add(newDish);
                  setState(() {
                    _loading = false;
                    _message = '';
                  });
                } else {
                  setState(() => _loading = false);
                  // // // print('Something went wrong');
                }
              }
              // // // print(addedDishes);
              Navigator.pop(context, addedDishes);
            }
          }
        } else {
          setState(() {
            _message = 'Please fill the required details';
          });
        }
      },
      text: 'ADD DISH'.tr(),
    );
  }

  //this will generate a new url for the given image key
  //the url expires in few seconds, so it needs to be saved
  void _getImageUrl() async {
    setState(() => _loading = true);
    ProvideImage provideImage = ProvideImage();
    if (_imagesList.isNotEmpty) {
      List<String> urls = await provideImage.getImageUrlList(_imagesList);
      setState(() {
        _imagesForDisplay = urls;
        _loading = false;
      });
    }
    setState(() => _loading = false);
  }

  //this will pre fill the data from the saved dishes
  void _dataPreFill(DishModel dishTemplate) {
    _dishNameInput.text = dishTemplate.productName;
    _priceInput.text = dishTemplate.price;
    _dishPrice = dishTemplate.price;
    _dishWeightInput.text = dishTemplate.dishWeight;
    _descriptionInput.text = dishTemplate.description;
    _isVeg = dishTemplate.foodType == 'veg' ? true : false;
    _imagesList = dishTemplate.images;
    if (dishTemplate.isHomeDelivery != null &&
        dishTemplate.isHomeDelivery == 'true') {
      _isHomeDelivery = dishTemplate.isHomeDelivery!;
      _deliveryChargeInput.text = dishTemplate.deliveryCharge!;
      _deliveryRadiusInput.text = dishTemplate.deliveryDistance!;
    } else {
      _isHomeDelivery = 'false';
      _deliveryChargeInput.text = '';
      _deliveryRadiusInput.text = '';
    }
    if (_imagesList.isNotEmpty) {
      _getImageUrl();
    }

    _selectedUnitType = dishTemplate.unitType;
    _selectedPriceType = dishTemplate.dishPriceType;
    setState(() {});
  }

  String totalPriceWithCommission(String dishPrice, commission) {
    if (dishPrice != '') {
      var total = ((double.parse(dishPrice) * commission) / 100) +
          double.parse(dishPrice);
      return total.toString();
    } else {
      return 0.toString();
    }
  }

  @override
  void dispose() {
    super.dispose();
    _supplyStartDateTimeInput.dispose();
    _supplyCloseDateTimeInput.dispose();
    _dishNameInput.dispose();
    _priceInput.dispose();
    _dishWeightInput.dispose();
    _descriptionInput.dispose();
    _deliveryChargeInput.dispose();
    _deliveryRadiusInput.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    final double commission =
        context.watch<GstAndCommissionProvider>().commission;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Menu Item').tr(),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Column(
              children: [
                if (templates.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(20.0),
                    child: _buildDishTemplateDropDown(theme),
                  ),
                Container(
                  padding: const EdgeInsets.all(20.0),
                  child: Form(
                    key: _addDishFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDishNameInput(theme),
                        const SizedBox(height: 20.0),
                        _dishPrice != null
                            ? Text(
                                '${'Total Price:'.tr()} ${_userData.currency} ${totalPriceWithCommission(_dishPrice, commission)}',
                                style: theme.textTheme.bodyText1,
                              )
                            : const Text(''),
                        const SizedBox(height: 5.0),
                        Row(
                          children: [
                            Expanded(
                              child: _buildDishPriceInput(theme),
                            ),
                            const SizedBox(width: 10.0),
                            SizedBox(
                              width: screenSize.width * 0.35,
                              child: _buildPriceTypeDropDownInput(theme),
                            )
                          ],
                        ),
                        const SizedBox(height: 30.0),
                        Text(
                          '${'Total Serving Count:'.tr()} ${_calculateTotal()}',
                          style: theme.textTheme.bodyText1,
                        ),
                        const SizedBox(height: 20.0),
                        Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      icon: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3.0),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: (_isLocalSelected == true)
                                              ? kChefPrimaryColor
                                              : Colors.black45,
                                        ),
                                      ),
                                      onPressed: _toggleIsLocal,
                                    ),
                                    Text(
                                      'My Clients',
                                      style: theme.textTheme.bodyText1,
                                    ).tr(),
                                  ],
                                ),
                                const SizedBox(height: 5.0),
                                Row(
                                  children: [
                                    IconButton(
                                      onPressed: _toggleIsGlobal,
                                      icon: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3.0),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: (_isGlobalSelected == true)
                                              ? theme.primaryColor
                                              : Colors.black45,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      'All Users',
                                      style: theme.textTheme.bodyText1,
                                    ).tr(),
                                  ],
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Column(
                                children: [
                                  SizedBox(
                                    width: screenSize.width * 0.3,
                                    child: _buildLocalServeInput(),
                                  ),
                                  const SizedBox(height: 5.0),
                                  SizedBox(
                                    width: screenSize.width * 0.3,
                                    child: _buildGlobalServeInput(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15.0),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildIn1ServingInput(theme),
                            ),
                            const SizedBox(width: 10.0),
                            SizedBox(
                              width: 110.0,
                              child: _buildUnitTypeDropdownInput(theme),
                            )
                          ],
                        ),
                        const SizedBox(height: 10.0),
                        _buildOrderCloseDateTime(context, theme),
                        const SizedBox(height: 10.0),
                        _buildDishSupplyStartDateTime(context, theme),
                        const SizedBox(height: 10.0),
                        _buildDishSupplyCloseDateTime(context, theme),
                        const SizedBox(height: 30.0),
                        Text(
                          'Select Supply Location:'.tr(),
                          style: theme.textTheme.bodyText1,
                        ),
                        const SizedBox(height: 10.0),
                        _buildSupplyLocationDropdownInput(screenSize, theme),
                        const SizedBox(height: 20.0),
                        _buildDescriptionInput(theme),
                        const SizedBox(height: 10.0),
                        _buildVegNonVegToggle(),
                        const SizedBox(height: 20.0),
                        Text(
                          'ADD DISH IMAGES',
                          style: theme.textTheme.bodyText1,
                        ).tr(),
                        Text(
                          'Upload clear images taken under good lighting.',
                          style: theme.textTheme.headline3!.copyWith(
                              color: const Color.fromRGBO(147, 159, 174, 1)),
                        ).tr(),
                        const SizedBox(height: 20.0),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: _imagesForDisplay != null
                              ? Row(
                                  children: List.generate(
                                      _imagesForDisplay.length,
                                      (index) => Stack(
                                            children: [
                                              Container(
                                                margin: const EdgeInsets.only(
                                                    bottom: 20.0, right: 5.0),
                                                width: 100.0,
                                                height: 100.0,
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          5.0),
                                                  child: CachedNetworkImage(
                                                    imageUrl: _imagesForDisplay[
                                                        index],
                                                    useOldImageOnUrlChange:
                                                        false,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context,
                                                            url) =>
                                                        const Center(
                                                            child:
                                                                CircularProgressIndicator()),
                                                    errorWidget: (context, url,
                                                            error) =>
                                                        const Icon(Icons.error),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                right: -4.0,
                                                top: -9.0,
                                                child: IconButton(
                                                  icon: const Icon(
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
                            if (_dishNameInput.text == '') {
                              Fluttertoast.showToast(
                                  msg: 'Please enter the dish name',
                                  toastLength: Toast.LENGTH_LONG);
                            } else {
                              FocusScope.of(context).unfocus();
                              _showUploadImageOptions(theme);
                            }
                          },
                          child: const UploadBox(
                            height: 80.0,
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        _buildHomeDeliveryCheckBox(theme),
                        if (_isHomeDelivery == 'true')
                          Row(
                            children: [
                              Expanded(child: _buildDeliveryPriceInput(theme)),
                              const SizedBox(width: 10.0),
                              Expanded(
                                child: _buildDeliveryRadiusInput(theme),
                              )
                            ],
                          ),
                        const SizedBox(height: 30.0),
                        _buildPublishDropdownInput(theme),
                        const SizedBox(height: 20.0),
                        Center(
                          child: _buildSubmitButton(),
                        ),
                        const SizedBox(height: 20.0),
                        Center(
                          child: ShowMessage(
                            message: _message,
                            isError: true,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
