import 'dart:io';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodapp_master/components/button_list_tile.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:foodapp_master/chef_image_library_screen.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/gst_and_commission_provider.dart';
import 'package:foodapp_master/providers/chef_data_provider.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/upload_s3.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/crop_image.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:foodapp_master/utilities/model_progress_hud.dart';
import 'package:provider/provider.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:toast/toast.dart';
import 'package:easy_localization/easy_localization.dart';

class ChefAddMenuItemScreen extends StatefulWidget {
  @override
  _ChefAddMenuItemScreenState createState() => _ChefAddMenuItemScreenState();
}

class _ChefAddMenuItemScreenState extends State<ChefAddMenuItemScreen> {
  var _dishNameInput = TextEditingController();
  var _dishItemColor = TextEditingController();
  var _dishAgeGroup = TextEditingController();
  var _priceInput = TextEditingController();
  var _dishWeightInput = TextEditingController();
  var _descriptionInput = TextEditingController();
  var _deliveryChargeInput = TextEditingController();
  var _deliveryRadiusInput = TextEditingController();
  var _countController = TextEditingController();
  var _itemPriceController = TextEditingController();

  final _orderCloseDateTimeInput = TextEditingController();
  final _supplyStartDateTimeInput = TextEditingController();
  DateTime _orderCloseDate;
  DateTime _pickedSupplyStartDate;
  final _supplyCloseDateTimeInput = TextEditingController();
  final _addDishFormKey = GlobalKey<FormState>();
  User _userData;
  String _message;
  List<String> _priceTypeList = [
    'Per Unit',
    'Per Box',
    'Per Piece',
    'Per Dozen',
    'Per Half Dozen'
  ];
  List<String> _unitType = ['gm', 'kg', 'lb', 'ml', 'litre'];
  List<String> _listOfAges = ["Under 10", "Under 14", "Under 16","Under 19","Under 23","Others"];
  List<String> _publish = ['Published', 'Un-Published'];
  bool _loading = false;
  String _dishName;
  String _itemColor;
  String _ageGroup = "Under 23";
  String _dishPrice;
  String _selectedPriceType;
  bool _isLocalSelected = false;
  bool _isGlobalSelected = false;
  int _localServeCount = 0;
  int _globalServeCount = 0;
  String _weightInOneServing;
  String _selectedUnitType;
  Address _supplyLocation;
  String _description;
  bool _isVeg = true;
  String publishStatus;
  String _isCODAvailable = 'false';
  String _isHomeDelivery = 'false';
  String _deliveryCharge = '0';
  String _deliveryDistance = '0';
  String itemPrice;
  String itemMRP;
  double itemCount;
  String sellingPrice;
  // String itemColor;
  // String ageGroup;


  DropdownButtonFormField _buildDropdownInput(List<String> list,String mValue) {
    return DropdownButtonFormField<String>(
      isExpanded: true,
      hint: Text(
        'Select From Here'.tr(),
        style: Theme.of(context).textTheme.bodyText1,
      ),
      validator: (value) {
        if (value == null) {
          return 'Please Select Age Group'.tr();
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
  List<String> _imagesList = [];

  List<String> _imagesForDisplay = [];
  List<DishModel> templates = [];

  var format = DateFormat("h:mma, dd MMMM yyyy");
  //////////
  DateTime selectedOrderCloseTime;
  DateTime selectedSupplyStartTime;
  User chefData;

  initState() {
    super.initState();
    _getUserData();
    _getTemplates();
    Provider.of<GstAndCommissionProvider>(context,listen: false).getData();
  }



  String selectedUnit;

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
    String currentUserPhone = await UserData().getCurrentUserPhone();
    var userDetails =
        await UserData().getChefData(phoneNumber: currentUserPhone);
    if (userDetails != null) {
      setState(() {
        _userData = userDetails.user;
        _loading = false;
      });
    }
  }





  //pick gallery image
  Future<void> _pickImage(ImageSource imageSource,String providerId, String productName) async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.getImage(source: imageSource);
      File croppedFile = await CropImage().crop(pickedImage);
      if (croppedFile != null) {
        Navigator.pop(context);
        setState(() => _loading = true);
        String uploadedImage = await UploadS3().uploadFile(filePicked: croppedFile);
        print("uploadedImage $productName");
        await UploadS3().uploadFileForOrderHistory(filePicked: croppedFile, providerId: providerId, dishName: productName,);
        setState(() {
          _imagesList.add(uploadedImage);
          _loading = false;
        });
        _getImageUrl();
      }
    } catch (e) {
      print("error $e");
    }
  }

  //pick image from camera
  Future<void> _pickCameraImage() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.getImage(source: ImageSource.camera);
      File croppedFile = await CropImage().crop(pickedImage);
      if (croppedFile != null) {
        Navigator.pop(context);
        setState(() => _loading = true);
        String uploadedImage =
            await UploadS3().uploadFile(filePicked: croppedFile);
        setState(() {
          _imagesList.add(uploadedImage);
          _loading = false;
        });
        _getImageUrl();
      }
    } catch (e) {
      print(e);
    }
  }

  //Remove uploaded image from list
  void _removeUploadedImage(index) {
    if (_imagesList != null && _imagesList.length > 0) {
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
          color: Color(0xff737373),
          child: Container(
            height: 250.0,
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
                      'UPLOAD ITEM IMAGES',
                      style: theme.textTheme.bodyText1
                          .copyWith(color: Colors.white),
                    ).tr(),
                  ),
                ),
                SizedBox(height: 10.0),
                ButtonListTile(
                  icon: Icons.insert_photo,
                  text: 'Gallery'.tr(),
                  onPressed:(){
                    String providerId =  PreferenceUtils.getString("userId");
                    print(providerId);
                    _pickImage(ImageSource.gallery,providerId,_dishName);
                  },
                ),
                ButtonListTile(
                  icon: Icons.camera_alt,
                  text: 'Camera'.tr(),
                  onPressed: (){
                    String providerId =  PreferenceUtils.getString("userId");
                    _pickImage(ImageSource.camera,providerId,_dishName);
                  },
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
                    if (selectedLibraryImages != null) {
                      setState(() {
                        _imagesList += selectedLibraryImages;
                      });
                      Navigator.pop(context);
                      _getImageUrl();
                    }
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
        'Saved Items',
        style: theme.textTheme.bodyText1,
      ),
      onChanged: (value) {},
      items: templates.map((DishModel dish) {
        return DropdownMenuItem<String>(
          value: dish.productName,
          onTap: () {
            _dataPreFill(dish);
          },
          child: new Text(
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
        if (value.isEmpty) {
          return 'Please enter the equipment Name';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Equipment Name'.tr(),
        labelTextStr: 'Equipment Name'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _dishName = value;
        });
      },
      onChanged: (value) {
        setState(() {
          _dishName = value;
        });
      },
    );
  }


  TextFormField _buildItemCountInput(ThemeData theme) {
    return TextFormField(
      controller: _countController,
      style: theme.textTheme.bodyText1,
      maxLength: 50,
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the equipment count';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Inventory Count'.tr(),
        labelTextStr: 'Inventory Count'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          itemCount = double.parse(value);
        });
      },
    );
  }

  TextFormField _buildDishPriceInput(ThemeData theme) {
    return TextFormField(
      controller: _priceInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the item amount';
        }
        else if(int.parse(value)>=int.parse(itemMRP)){
          return 'Selling Price has to be less than MRP';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: 'Selling Price'.tr(),
          labelTextStr: 'Selling Price'.tr(),
          prefixText: '${_userData?.currency} '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          sellingPrice = value;
        });
      },
      onSaved: (value) {
        setState(() {
          sellingPrice = value;
        });
      },
    );
  }

  DropdownButtonFormField<String> _buildPriceTypeDropDownInput(ThemeData theme) {
    return DropdownButtonFormField(
      value: _selectedPriceType ?? _priceTypeList[0],
      onChanged: (value) {
        setState(() {
          _selectedPriceType = value;
        });
      },
      items: _priceTypeList.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: new Text(
            value,
            style: theme.textTheme.bodyText1,
          ),
        );
      }).toList(),
      decoration: InputStyle.textFieldStyle(hintTextStr: 'Price Type'.tr()),
      onSaved: (value) {
        setState(() {
          _selectedPriceType = value;
        });
      },
    );
  }

  TextFormField _buildItemMRPInput(ThemeData theme) {
    return TextFormField(
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the item amount';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: 'Equipment MRP'.tr(),
          labelTextStr: 'Equipment MRP'.tr(),
          prefixText: '${_userData?.currency} '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          itemMRP = value;
        });
      },
      onSaved: (value) {
        setState(() {
          itemMRP = value;
        });
      },
    );
  }

  DropdownButtonFormField<String> _buildItemTypeDropDownInput(ThemeData theme) {
    return DropdownButtonFormField(
      value: _selectedPriceType ?? _priceTypeList[0],
      onChanged: (value) {
        setState(() {
          _selectedPriceType = value;
        });
      },
      items: _priceTypeList.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: new Text(
            value,
            style: theme.textTheme.bodyText1,
          ),
        );
      }).toList(),
      decoration: InputStyle.textFieldStyle(hintTextStr: 'Price Type'.tr()),
      onSaved: (value) {
        setState(() {
          _selectedPriceType = value;
        });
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
        if (_isLocalSelected == true) {
          if (value.isEmpty || value == '0') {
            return 'Required';
          }
        }
        return null;
      },
      decoration: InputDecoration(
          filled: true, border: InputBorder.none, hintText: '0'),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          _isLocalSelected = true;
          _localServeCount = int.tryParse(value);
        });
      },
      onSaved: (value) {
        setState(() {
          _localServeCount = int.tryParse(value);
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
        if (_isGlobalSelected == true) {
          if (value.isEmpty || value == '0') {
            return 'Required';
          }
        }
        return null;
      },
      decoration: InputDecoration(
        filled: true,
        border: InputBorder.none,
        hintText: '0',
      ),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (value) {
        setState(() {
          _isGlobalSelected = true;
          _globalServeCount = int.tryParse(value);
        });
      },
      onSaved: (value) {
        setState(() {
          _globalServeCount = int.tryParse(value);
        });
      },
    );
  }

  TextFormField _buildIn1ServingInput(ThemeData theme) {
    return TextFormField(
      controller: _dishWeightInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter serving weight';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Weight'.tr(),
        labelTextStr: 'Weight'.tr(),
      ),
      keyboardType: TextInputType.number,
      onSaved: (value) {
        setState(() {
          _weightInOneServing = value;
        });
      },
    );
  }

  DropdownButtonFormField<String> _buildUnitTypeDropdownInput(ThemeData theme) {
    return DropdownButtonFormField(
      hint: Text(
        'Select unit'.tr(),
        style: theme.textTheme.bodyText1,
      ),
      value: _selectedUnitType ?? _unitType[0],
      onChanged: (value) {
        setState(() {
          _selectedUnitType = value;
        });
      },
      items: _unitType.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: new Text(
            value,
            style: theme.textTheme.bodyText1,
          ),
        );
      }).toList(),
      decoration: InputStyle.textFieldStyle(),
      onSaved: (value) {
        setState(() {
          _selectedUnitType = value;
        });
      },
    );
  }



  DropdownButtonFormField _buildSupplyLocationDropdownInput(Size screenSize, ThemeData theme) {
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
                    data.address ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyText1,
                  )))
              .toList()
          : null,
      value: _supplyLocation != null
          ? _supplyLocation
          : _userData != null
              ? _userData.addresses[0]
              : null,
      onChanged: (value) {
        setState(() {
          _supplyLocation = value;
        });
      },
      onSaved: (value) {
        setState(() {
          _supplyLocation = value;
        });
      },
    );
  }

  TextFormField _buildItemColor(ThemeData theme) {
    return TextFormField(
      controller: _dishItemColor,
      style: theme.textTheme.bodyText1,
      maxLength: 50,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the Item Color';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Item Color'.tr(),
        labelTextStr: 'Item Color'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _itemColor = value;
        });
      },
    );
  }

  TextFormField _buildAgeGroup(ThemeData theme) {
    return TextFormField(
      controller: _dishAgeGroup,
      style: theme.textTheme.bodyText1,
      maxLength: 50,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the Item Color';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Age Group'.tr(),
        labelTextStr: 'Age Group'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _ageGroup = value;
        });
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
        if (value.isEmpty) {
          return 'Please enter item description';
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr:
              'Ex - This Cricket Bat is a high-quality Grade 1 Poplar Willow bat. It has traditional bat profile for all-round play and dominance. It is the spearhead of Kookaburra poplar Willow range\n\nIts powerful profile, big edges and excellent graphics make it ideal for the stroke maker who likes to take control and lead by example.'
                .tr(),
        labelTextStr: 'Description'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _description = value;
        });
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
        SizedBox(height: 10.0),
        Text('Veg').tr(),
        Spacer(),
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
        SizedBox(height: 10.0),
        Text('Non Veg').tr()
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

  Widget _buildCODCheckBox(ThemeData theme) {
    return Row(
      children: [
        Text(
          'Is COD available?'.toUpperCase(),
          style: theme.textTheme.bodyText1,
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 5.0),
          child: Checkbox(
            value: _isCODAvailable == 'false' ? false : true,
            activeColor: theme.primaryColor,
            onChanged: (value) {
              setState(() {
                _isCODAvailable = value.toString();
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
        if (value.isEmpty) {
          return 'Please enter delivery charge'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: '0'.tr(),
          labelTextStr: 'Delivery Charge'.tr(),
          prefixText: '${_userData?.currency} '),
      keyboardType: TextInputType.number,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onSaved: (value) {
        setState(() {
          _deliveryCharge = value;
        });
      },
    );
  }

  TextFormField _buildDeliveryRadiusInput(ThemeData theme) {
    return TextFormField(
      controller: _deliveryRadiusInput,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter delivery distance'.tr();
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
        setState(() {
          _deliveryDistance = value;
        });
      },
    );
  }

  //this the main post body which will be sent
  Future<Map> _postBody(commission) async {
    String servingArea;
    String dishPriceWithCommission = totalPriceWithCommission(sellingPrice, commission);

    Map postBody = {
      'userId': PreferenceUtils.getString('userId'),
      'phoneNumber': PreferenceUtils.getString('userPhone'),
      'productName': _dishName,
      'price': itemMRP,
      'currency': _userData.currency,
      'priceWithCommission': dishPriceWithCommission,
      'dishPriceType': _selectedPriceType,
      'servingArea': servingArea,
      'servingCount': itemCount ,
      'dishWeight': _weightInOneServing,
      'unitType': _selectedUnitType,
      'pickUpLocationId': _supplyLocation.addressId.toString(),
      'supplyLocation': _supplyLocation.address.toString(),
      'description': _description,
      'sellingPrice': sellingPrice,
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
      "isCodAvailable" : _isCODAvailable,
      "itemColor" : _itemColor,
      "ageGroup": _ageGroup,
      "sellerName": "${_userData.fullName}" ,
      "appId" : "cricview_ecom",

    };
    print(postBody);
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
                    ? 'Activate My Item'.tr()
                    : 'Save My Item'.tr(),
                style: theme.textTheme.bodyText1,
              ),
            ),
          )
          .toList(),
      value: publishStatus ?? _publish[1],
      onChanged: (value) {
        setState(() {
          publishStatus = value;
        });
      },
      onSaved: (value) {
        setState(() {
          publishStatus = value;
        });
      },
    );
  }


  DropdownButtonFormField _buildDescriptionDropdownInput(ThemeData theme) {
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
                    ? 'Activate My Item'.tr()
                    : 'Save My Item'.tr(),
                style: theme.textTheme.bodyText1,
              ),
            ),
          )
          .toList(),
      value: publishStatus ?? _publish[1],
      onChanged: (value) {
        setState(() {
          publishStatus = value;
        });
      },
      onSaved: (value) {
        setState(() {
          publishStatus = value;
        });
      },
    );
  }

  LargeButton _buildSubmitButton(commission) {
    return LargeButton(
      onPressed: () async {
        if (_addDishFormKey.currentState.validate() &&  _imagesList.length > 0) {
          FocusScope.of(context).unfocus();
          _addDishFormKey.currentState.save();
            _addDishFormKey.currentState.save();

            if (_userData.userStatus == 'InActive' &&
                publishStatus == 'Published') {
              Toast.show('Your account is pending for approval'.tr(), context,
                  duration: Toast.LENGTH_LONG, gravity: Toast.BOTTOM);
            } else {
              List<DishModel> addedDishes = [];

              // if (_isLocalSelected) {
              Map postBody = await _postBody(commission);
              setState(() => _loading = true);
              DishModel newDish = await Dish().addDish(postBody: postBody);
              if (newDish != null) {
                addedDishes.add(newDish);
                setState(() {
                  _loading = false;
                  _message = '';
                });
              } else {
                setState(() => _loading = false);
                print('Something went wrong');
              }
              Navigator.pop(context, addedDishes);
            }
        } else {
          setState(() {
            _message = 'Please fill the required details and Upload atleast 1 image';
          });
        }
      },
      text: 'ADD ITEM'.tr(),
    );
  }

  //this will generate a new url for the given image key
  //the url expires in few seconds, so it needs to be saved
  void _getImageUrl() async {
    print("getImageUrl Id acalled");
    setState(() => _loading = true);
    if (_imagesList != null) {
      ProvideImage provideImage = ProvideImage();
      if (_imagesList.length > 0) {
        List<String> urls = await provideImage.getImageUrlList(_imagesList);
        print("getImageUrl Id acalled $urls");
        setState(() {
          _imagesForDisplay = urls;
          _loading = false;
        });
      }
      setState(() => _loading = false);
    }
  }

  //this will pre fill the data from the saved dishes
  void _dataPreFill(DishModel dishTemplate) {
    _dishNameInput.text = dishTemplate.productName;
    _priceInput.text = dishTemplate.price;
    _dishPrice = dishTemplate.price;
    _dishWeightInput.text = dishTemplate.dishWeight;
    _descriptionInput.text = dishTemplate.description;
    _isVeg = dishTemplate.foodType == 'veg' ? true : false;
    _imagesList = dishTemplate.images ?? [];
    print('images list $_imagesList');
    if (dishTemplate.isHomeDelivery != null &&
        dishTemplate.isHomeDelivery == 'true') {
      _isHomeDelivery = dishTemplate.isHomeDelivery;
      _deliveryChargeInput.text = dishTemplate.deliveryCharge;
      _deliveryRadiusInput.text = dishTemplate.deliveryDistance;
    } else {
      _isHomeDelivery = 'false';
      _deliveryChargeInput.text = '';
      _deliveryRadiusInput.text = '';
    }
    if (_imagesList != null && _imagesList.length > 0) {
      _getImageUrl();
    }

    _selectedUnitType = dishTemplate.unitType;
    _selectedPriceType = dishTemplate.dishPriceType;
    setState(() {});
  }

  String totalPriceWithCommission(String dishPrice, commission) {
    if (dishPrice != '' ) {
      print("_dishPrice $_dishPrice");
      var total = int.parse(dishPrice) - ((int.parse(dishPrice) * commission) / 100);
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
    final double commission = context.watch<GstAndCommissionProvider>().commission;
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Add Supplies').tr(),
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
                if (templates.length > 0)
                  Container(
                    padding: EdgeInsets.all(20.0),
                    child: _buildDishTemplateDropDown(theme),
                  ),
                Container(
                  padding: EdgeInsets.all(20.0),
                  child: Form(
                    key: _addDishFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildDishNameInput(theme),
                        // _buildItemPriceInput(theme),
                        // _buildSupplyLocationDropdownInput(screenSize, theme),
                        _buildItemCountInput(theme),
                        // _buildDishWeightInput(theme),
                        Row(
                          children: [
                            Expanded(
                              child: _buildItemMRPInput(theme),
                            ),
                            SizedBox(width: 10.0),
                            SizedBox(
                              width: screenSize.width * 0.35,
                              child: _buildPriceTypeDropDownInput(theme),
                            )
                          ],
                        ),
                        SizedBox(height: 20.0),
                        sellingPrice != null
                            ? Text(
                                'You Will receive:'.tr() +
                                    ' ${_userData?.currency} ${totalPriceWithCommission(sellingPrice, commission)}',
                                style: theme.textTheme.bodyText1,
                              )
                            : Text(''),
                        SizedBox(height: 5.0),


                        Row(
                          children: [
                            Expanded(
                              child: _buildDishPriceInput(theme),
                            ),
                            SizedBox(width: 10.0),
                            SizedBox(
                              width: screenSize.width * 0.35,
                              child: _buildPriceTypeDropDownInput(theme),
                            )
                          ],
                        ),
                        // SizedBox(height: 30.0),
                        // Text(
                        //   'Total Serving Count:'.tr() +
                        //       ' ' +
                        //       '${_calculateTotal()}',
                        //   style: theme.textTheme.bodyText1,
                        // ),
                        // SizedBox(height: 20.0),
                        // Row(
                        //   children: [
                        //     Column(
                        //       crossAxisAlignment: CrossAxisAlignment.start,
                        //       children: [
                        //         Row(
                        //           children: [
                        //             IconButton(
                        //               icon: Padding(
                        //                 padding: EdgeInsets.only(bottom: 3.0),
                        //                 child: Icon(
                        //                   Icons.check_circle,
                        //                   color: (_isLocalSelected == true)
                        //                       ? kChefPrimaryColor
                        //                       : Colors.black45,
                        //                 ),
                        //               ),
                        //               onPressed: _toggleIsLocal,
                        //             ),
                        //             Text(
                        //               'My Clients',
                        //               style: theme.textTheme.bodyText1,
                        //             ).tr(),
                        //           ],
                        //         ),
                        //         SizedBox(height: 5.0),
                        //         Row(
                        //           children: [
                        //             IconButton(
                        //               onPressed: _toggleIsGlobal,
                        //               icon: Padding(
                        //                 padding: EdgeInsets.only(bottom: 3.0),
                        //                 child: Icon(
                        //                   Icons.check_circle,
                        //                   color: (_isGlobalSelected == true)
                        //                       ? theme.primaryColor
                        //                       : Colors.black45,
                        //                 ),
                        //               ),
                        //             ),
                        //             Text(
                        //               'All Users',
                        //               style: theme.textTheme.bodyText1,
                        //             ).tr(),
                        //           ],
                        //         ),
                        //       ],
                        //     ),
                        //     Padding(
                        //       padding: const EdgeInsets.only(left: 10.0),
                        //       child: Column(
                        //         children: [
                        //           Container(
                        //             width: screenSize.width * 0.3,
                        //             child: _buildLocalServeInput(),
                        //           ),
                        //           SizedBox(height: 5.0),
                        //           Container(
                        //             width: screenSize.width * 0.3,
                        //             child: _buildGlobalServeInput(),
                        //           ),
                        //         ],
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        SizedBox(height: 15.0),
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: _buildIn1ServingInput(theme),
                            ),
                            SizedBox(width: 10.0),
                            Container(
                              width: 110.0,
                              child: _buildUnitTypeDropdownInput(theme),
                            )
                          ],
                        ),

                        ////////////////////////////////////////////////////
                        // _buildOrderCloseDateTime(context, theme),
                        // SizedBox(height: 10.0),
                        // _buildDishSupplyStartDateTime(context, theme),
                        // SizedBox(height: 10.0),
                        // _buildDishSupplyCloseDateTime(context, theme),
                        SizedBox(height: 50.0),
                        ////////////////
                        Text(
                          'Select Supply Location:'.tr(),
                          style: theme.textTheme.bodyText1,
                        ),
                        SizedBox(height: 10.0),
                        _buildSupplyLocationDropdownInput(screenSize, theme),
                        SizedBox(height: 20.0),
                        _buildItemColor(theme),
                        // _buildAgeGroup(theme),
                        SizedBox(height: 20.0),
                        Text(
                          'Select Age Group'.tr(),
                          style: theme.textTheme.bodyText1,
                        ),
                        SizedBox(height: 10.0),
                        _buildDropdownInput(_listOfAges,_ageGroup),
                        _buildDescriptionInput(theme),
                        SizedBox(height: 10.0),
                        // _buildVegNonVegToggle(),
                        //////////////////////
                        SizedBox(height: 20.0),
                        Text(
                          'ADD IMAGES',
                          style: theme.textTheme.bodyText1,
                        ).tr(),
                        Text(
                          'Upload clear images taken under good lighting.',
                          style: theme.textTheme.headline3.copyWith(
                              color: Color.fromRGBO(147, 159, 174, 1)),
                        ).tr(),
                        Text(
                          'Do not upload any inappropriate image',
                          style: theme.textTheme.headline3.copyWith(
                              color: Colors.red),
                        ).tr(),
                        SizedBox(height: 20.0),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: _imagesForDisplay.length > 0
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
                            _showUploadImageOptions(theme);
                          },
                          child: UploadBox(
                            height: 80.0,
                          ),
                        ),
                        ///////////////////////////////
                        // SizedBox(height: 20.0),
                        _buildCODCheckBox(theme),
                        _buildHomeDeliveryCheckBox(theme),
                        if (_isHomeDelivery == 'true')
                          Row(
                            children: [
                              Expanded(child: _buildDeliveryPriceInput(theme)),
                              SizedBox(width: 10.0),
                              Expanded(
                                child: _buildDeliveryRadiusInput(theme),
                              )
                            ],
                          ),
                        SizedBox(height: 30.0),
                        _buildPublishDropdownInput(theme),
                        SizedBox(height: 20.0),
                        Center(
                          child: _buildSubmitButton(commission),
                        ),
                        SizedBox(height: 20.0),
                        Center(
                          child: ShowMessage(
                            message: _message,
                            isError: true,
                          ),
                        ),
                        SizedBox(height: 10.0),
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
