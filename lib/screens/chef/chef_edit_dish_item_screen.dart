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
import '../../models/user_model.dart' as user;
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

class ChefEditDishItemScreen extends StatefulWidget {
  const ChefEditDishItemScreen({super.key, required this.dishData});
  final DishModel dishData;
  @override
  State<ChefEditDishItemScreen> createState() => _ChefEditDishItemScreenState();
}

class _ChefEditDishItemScreenState extends State<ChefEditDishItemScreen> {
  final ProvideImage _provideImage = ProvideImage();
  user.User _userData = user.User(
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
  late DishModel dish;
  String supplyStartDateTime = '';
  DateTime _orderCloseDate = DateTime.now();
  DateTime _pickedSupplyStartDate = DateTime.now();
  String supplyCloseDateTime = '';
  String _orderCloseDateTime = '';
  bool _isVeg = false;
  List<String> _imagesList = [];
  List<String> _images = [];

  TextEditingController _supplyStartDateTimeInput = TextEditingController();
  TextEditingController _supplyCloseDateTimeInput = TextEditingController();
  TextEditingController _orderCloseDateTimeInput = TextEditingController();

  bool _isLocalSelected = false;
  bool _isGlobalSelected = false;

  @override
  void initState() {
    super.initState();
    dish = widget.dishData;
    _orderCloseDateTimeInput =
        TextEditingController(text: dish.orderCloseDateTime);
    _supplyStartDateTimeInput =
        TextEditingController(text: dish.dishSupplyStartDateTime);
    _supplyCloseDateTimeInput =
        TextEditingController(text: dish.dishSupplyCloseDateTime);
    _isVeg = dish.foodType == 'veg' ? true : false;
    _imagesList = dish.images;

    _isLocalSelected = dish.servingArea == 'local' ? true : false;
    _isGlobalSelected = dish.servingArea == 'global' ? true : false;
    _isHomeDelivery = dish.isHomeDelivery == 'false' ? 'false' : 'true';
    _getUserData();
    servingCount = dish.servingCount;
  }

  final _updateDishFormKey = GlobalKey<FormState>();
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
  String _selectedPriceType = '';

  int _localServeCount = 0;
  int _globalServeCount = 0;
  String _weightInOneServing = '';
  String _selectedUnitType = '';
  String _dishSupplyStartDateTime = '';
  String _dishSupplyCloseDateTime = '';
  late user.Address _supplyLocation;
  String _description = '';
  String publishStatus = '';

  String selectedUnit = '';
  String _isHomeDelivery = '';
  String _deliveryCharge = '';
  String _deliveryDistance = '';

  var format = DateFormat("h:mma, dd MMMM yyyy");
  DateTime selectedOrderCloseTime = DateTime.now();
  DateTime selectedSupplyStartTime = DateTime.now();
  int servingCount = 0;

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
        _getImageUrl();
      }
    }
  }

  //on edit screen only one serving area will be shown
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

  //calculate total item quantity local + global
  int _calculateTotal() {
    _localServeCount = 0;
    _globalServeCount = 0;
    return _localServeCount + _globalServeCount;
  }

  //pick gallery image
  Future<void> _pickGalleryImage() async {
    ImagePicker picker = ImagePicker();
    // try {
    final pickedImage = await picker.pickImage(source: ImageSource.gallery);
    CroppedFile? croppedFile = await CropImage().crop(pickedImage, context);
    if (croppedFile != null) {
      Navigator.pop(context);
      setState(() => _loading = true);
      String? uploadedImage = await UploadS3()
          .uploadFile(filePicked: croppedFile, productName: dish.productName);
      String imageKey =
          '${PreferenceUtils.getString('userId')}/${dish.productName}/$uploadedImage';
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
    if (croppedFile != null) {
      Navigator.pop(context);
      setState(() => _loading = true);
      String? uploadedImage = await UploadS3()
          .uploadFile(filePicked: croppedFile, productName: dish.productName);
      String imageKey =
          '${PreferenceUtils.getString('userId')}/${dish.productName}/$uploadedImage';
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
    setState(() {
      _images.removeAt(index);
      _imagesList.removeAt(index);
    });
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
                          builder: (context) => const ChefImageLibraryScreen(),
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

  TextFormField _buildDishNameInput(ThemeData theme) {
    return TextFormField(
      initialValue: dish.productName,
      maxLength: 50,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter the dish name'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Dish Name'.tr(),
        labelTextStr: 'Dish Name'.tr(),
      ),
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
      initialValue: dish.price,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter the dish amount'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: 'Dish Price'.tr(),
          labelTextStr: 'Dish Price'.tr(),
          prefixText: '${dish.currency} '),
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
      value: dish.dishPriceType,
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
      initialValue: dish.servingCount.toString(),
      validator: (value) {
        if (value != null) {
          if (_isLocalSelected == true) {
            if (value.isEmpty || value == '0') {
              return 'Required'.tr();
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
          servingCount = 0;
          _isLocalSelected = true;
          _localServeCount = int.parse(value);
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _localServeCount = int.parse(value);
          });
        }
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
      initialValue: dish.servingCount.toString(),
      validator: (value) {
        if (value != null) {
          if (_isGlobalSelected == true) {
            if (value.isEmpty || value == '0') {
              return 'Required'.tr();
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
          servingCount = 0;
          _isGlobalSelected = true;
          _globalServeCount = int.parse(value);
        });
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _globalServeCount = int.parse(value);
          });
        }
      },
    );
  }

  TextFormField _buildIn1ServingInput(ThemeData theme) {
    return TextFormField(
      initialValue: dish.dishWeight,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter serving weight'.tr();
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
      value: dish.unitType.tr(),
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
            return 'Please select supply start date & time'.tr();
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Order Close Date & Time'.tr(),
          labelText: 'Order Close Date & Time'.tr(),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
            onPressed: () {
              setState(() {
                _supplyStartDateTimeInput.clear();
                _supplyCloseDateTimeInput.clear();
              });
              DateTime today = DateTime.now();
              DatePicker.showDatePicker(context,
                  showTitleActions: true,
                  minTime: DateTime(today.year, today.month, today.day),
                  maxTime: DateTime(today.year, today.month, today.day + 5),
                  onChanged: (date) {}, onConfirm: (date) {
                String pickedDate = DateFormat("d MMMM y").format(date);
                setState(() {
                  _orderCloseDate = DateTime(date.year, date.month, date.day,
                      date.hour, date.minute, 0);
                });

                DatePicker.showTime12hPicker(context, onConfirm: (time) {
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
          )),
      onTap: () {
        setState(() {
          _supplyStartDateTimeInput.clear();
          _supplyCloseDateTimeInput.clear();
        });
        DateTime today = DateTime.now();
        DatePicker.showDatePicker(context,
            showTitleActions: true,
            minTime: DateTime(today.year, today.month, today.day),
            maxTime: DateTime(today.year, today.month, today.day + 5),
            onChanged: (date) {}, onConfirm: (date) {
          String pickedDate = DateFormat("d MMMM y").format(date);
          setState(() {
            _orderCloseDate = DateTime(
                date.year, date.month, date.day, date.hour, date.minute, 0);
          });

          DatePicker.showTime12hPicker(context, onConfirm: (time) {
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
            return 'Please select supply start date & time'.tr();
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Dish Supply Date & Time'.tr(),
          labelText: 'Dish Supply Date & Time'.tr(),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
            onPressed: () {
              setState(() {
                _supplyCloseDateTimeInput.clear();
              });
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
              }, currentTime: DateTime.now(), locale: LocaleType.en);
            },
          )),
      onTap: () {
        setState(() {
          _supplyCloseDateTimeInput.clear();
        });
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
              if (selectedSupplyStartTime.difference(selectedOrderCloseTime) >=
                  const Duration(minutes: 45)) {
                _supplyStartDateTimeInput.text = '$pickedTime, $pickedDate';
              } else {
                Fluttertoast.showToast(
                    msg: 'Minimum time gap is 45 mins, Please choose again',
                    toastLength: Toast.LENGTH_LONG);
              }
            });
          });
        }, currentTime: DateTime.now(), locale: LocaleType.en);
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
            return 'Please select supply close date & time'.tr();
          }
        }
        return null;
      },
      decoration: InputDecoration(
          hintText: 'Dish Supply Close Date & Time'.tr(),
          labelText: 'Dish Supply Close Date & Time'.tr(),
          suffixIcon: IconButton(
            icon: const Icon(
              Icons.watch_later,
              color: Colors.red,
            ),
            onPressed: () {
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
            },
          )),
      onTap: () {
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
      },
      onSaved: (value) {
        if (value != null) {
          setState(() {
            _dishSupplyCloseDateTime = value;
          });
        }
      },
    );
  }

  DropdownButtonFormField _buildSupplyLocationDropdownInput(ThemeData theme) {
    late user.Address selectedAddress;
    user.Address? add;
    selectedAddress = _userData.addresses.singleWhere(
        (element) => element.addressId == dish.pickUpLocationId,
        orElse: () =>
            add ??
            user.Address(
                addressId: '',
                address: '',
                pickupLocation:
                    user.PickupLocation(long: "28.7041", lat: "77.1025")));

    return DropdownButtonFormField<user.Address>(
      isExpanded: true,
      hint: const Text('Select Pickup Location').tr(),
      validator: (value) {
        if (value == null) {
          return 'Please select pickup location'.tr();
        }
        return null;
      },
      items: _userData != null
          ? _userData.addresses
              .map((user.Address data) => DropdownMenuItem(
                  value: data,
                  child: Text(
                    data.address,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyText1,
                  )))
              .toList()
          : null,
      value: selectedAddress,
      onChanged: (value) {
        setState(() {
          _supplyLocation = value!;
        });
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
    return TextFormField(
      initialValue: dish.description,
      maxLines: 4,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value != null) {
          if (value.isEmpty) {
            return 'Please enter a dish description'.tr();
          }
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Description'.tr(),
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

  Row _buildVegNonVegToggle(ThemeData theme) {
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
            color: _isVeg ? theme.primaryColor : Colors.black45,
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
            color: _isVeg ? Colors.black45 : theme.primaryColor,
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
      initialValue: dish.deliveryCharge,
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
      initialValue: dish.deliveryDistance,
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

  //This is the final post body to be sent
  Future<Map> _postBody() async {
    int servingCount;

    if (dish.servingArea == 'global') {
      servingCount = _globalServeCount;
    } else {
      servingCount = _localServeCount;
    }

    double dishPriceWithCommission = ((int.parse(_dishPrice) *
                context.read<GstAndCommissionProvider>().commission) /
            100) +
        int.parse(_dishPrice);

    Map postBody = {
      "productOfferingId": dish.productOfferingId,
      'userId': dish.userId,
      'phoneNumber': dish.phoneNumber,
      "productStatus": dish.productStatus,
      'productName': _dishName,
      'price': _dishPrice,
      'priceWithCommission': dishPriceWithCommission.toString(),
      'dishPriceType': _selectedPriceType,
      'servingArea': dish.servingArea,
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
    };
    return postBody;
  }

  void _updateDish() async {
    setState(() {
      _loading = true;
    });
    Map postBody = await _postBody();
    DishModel? updatedDish =
        await Dish().update(postBody: postBody, dishId: dish.productOfferingId);
    if (updatedDish != null) {
      setState(() {
        _loading = false;
        _message = '';
      });
      Navigator.pop(context, updatedDish);
    } else {
      setState(() {
        _loading = false;
        _message = 'Something went wrong';
      });
    }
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
              value: data,
              child: Text(
                data == 'Published' ? 'Activate My Dish' : 'Save My Dish',
                style: theme.textTheme.bodyText1,
              ),
            ),
          )
          .toList(),
      value: dish.publishStatus,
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
        if (_updateDishFormKey.currentState!.validate()) {
          _updateDishFormKey.currentState?.save();

          _updateDish();
        } else {
          setState(() {
            _message = 'Please fill the required details';
          });
        }
      },
      text: 'UPDATE DISH'.tr(),
    );
  }

  Widget imageWidget(String imageUrl) {
    try {
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
      );
    } catch (e) {
      return Image.asset('assets/images/no-image.png');
    }
  }

  void _getImageUrl() async {
    setState(() => _loading = true);
    ProvideImage provideImage = ProvideImage();
    if (_imagesList.isNotEmpty) {
      List<String> urls = await provideImage.getImageUrlList(_imagesList);
      setState(() {
        _images = urls;
        _loading = false;
      });
    }
    setState(() => _loading = false);
  }

  String totalPriceWithCommission(String dishPrice, commission) {
    if (dishPrice != '') {
      var total =
          ((int.parse(dishPrice) * commission) / 100) + int.parse(dishPrice);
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
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double commission =
        context.watch<GstAndCommissionProvider>().commission;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Menu Item'),
      ),
      body: ModalProgressHUD(
        inAsyncCall: _loading,
        child: SingleChildScrollView(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              FocusScope.of(context).unfocus();
            },
            child: Container(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: _updateDishFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDishNameInput(theme),
                    const SizedBox(height: 20.0),
                    if (_dishPrice != null)
                      Text(
                        '${'Total Price:'.tr()} ${dish.currency} ${totalPriceWithCommission(_dishPrice, commission)}',
                        style: theme.textTheme.bodyText1,
                      ),
                    const SizedBox(height: 5.0),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDishPriceInput(theme),
                        ),
                        const SizedBox(width: 10.0),
                        SizedBox(
                          width: 150.0,
                          child: _buildPriceTypeDropDownInput(theme),
                        )
                      ],
                    ),
                    const SizedBox(height: 30.0),
                    Text(
                      'Total Serving Count: ${servingCount + _calculateTotal()}',
                      style: theme.textTheme.bodyText1,
                    ),
                    const SizedBox(height: 20.0),
                    Row(
                      children: [
                        dish.servingArea == 'local'
                            ? Expanded(
                                child: Row(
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
                                    const SizedBox(height: 10.0),
                                    const Text(
                                      'My Clients',
                                      style: kInputTextStyle,
                                    ),
                                    const SizedBox(width: 20.0),
                                    Expanded(
                                      child: Container(
                                        child: _buildLocalServeInput(),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            : Container(),
                        dish.servingArea == 'global'
                            ? Expanded(
                                child: Row(
                                  children: [
                                    IconButton(
                                      onPressed: () {},
                                      icon: Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 3.0),
                                        child: Icon(
                                          Icons.check_circle,
                                          color: (_isGlobalSelected == true)
                                              ? kChefPrimaryColor
                                              : Colors.black45,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 10.0),
                                    const Text(
                                      'All Users',
                                      style: kInputTextStyle,
                                    ),
                                    const SizedBox(width: 20.0),
                                    Expanded(
                                      child: Container(
                                        child: _buildGlobalServeInput(),
                                      ),
                                    )
                                  ],
                                ),
                              )
                            : Container(),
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
                    const Text(
                      'Select Supply Location:',
                      style: kInputTextStyle,
                    ),
                    const SizedBox(height: 10.0),
                    _buildSupplyLocationDropdownInput(theme),
                    const SizedBox(height: 20.0),
                    const SizedBox(height: 10.0),
                    _buildDescriptionInput(theme),
                    const SizedBox(height: 10.0),
                    _buildVegNonVegToggle(theme),
                    const SizedBox(height: 20.0),
                    Text(
                      'ADD DISH IMAGES',
                      style: theme.textTheme.bodyText1,
                    ),
                    Text(
                      'Upload clear images taken under good lighting.',
                      style: theme.textTheme.headline3!.copyWith(
                          color: const Color.fromRGBO(147, 159, 174, 1)),
                    ),
                    const SizedBox(height: 20.0),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _images != null
                          ? Row(
                              children: List.generate(
                                  _images.length,
                                  (index) => Stack(
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(
                                                bottom: 20.0, right: 5.0),
                                            width: 100.0,
                                            height: 100.0,
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(5.0),
                                              child: CachedNetworkImage(
                                                imageUrl: _images[index],
                                                useOldImageOnUrlChange: false,
                                                fit: BoxFit.cover,
                                                placeholder: (context, url) =>
                                                    const Center(
                                                        child:
                                                            CircularProgressIndicator()),
                                                errorWidget:
                                                    (context, url, error) =>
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
                          : const SizedBox(),
                    ),
                    GestureDetector(
                      onTap: () {
                        _showUploadImageOptions(theme);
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
          ),
        ),
      ),
    );
  }
}
