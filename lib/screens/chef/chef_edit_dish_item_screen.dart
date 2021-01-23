import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:foodapp_master/components/button_list_tile.dart';
import 'package:foodapp_master/components/large_button.dart';
import 'package:foodapp_master/components/show_message.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/models/user_model.dart';
import 'package:foodapp_master/providers/gst_and_commission_provider.dart';
import 'package:foodapp_master/services/dish.dart';
import 'package:foodapp_master/services/provide_image.dart';
import 'package:foodapp_master/services/upload_s3.dart';
import 'package:foodapp_master/services/user_data.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:foodapp_master/utilities/crop_image.dart';
import 'package:foodapp_master/utilities/input_decoration_style.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:foodapp_master/utilities/model_progress_hud.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:toast/toast.dart';

class ChefEditItemScreen extends StatefulWidget {
  ChefEditItemScreen({@required this.itemData});
  final DishModel itemData;
  @override
  _ChefEditItemScreenState createState() => _ChefEditItemScreenState();
}

class _ChefEditItemScreenState extends State<ChefEditItemScreen> {
  ProvideImage _provideImage = ProvideImage();
  User _userData;
  DishModel item;
  // String supplyStartDateTime;
  // DateTime _orderCloseDate;
  // DateTime _pickedSupplyStartDate;
  // String supplyCloseDateTime;
  String _orderCloseDateTime;
  bool _isVeg = false;
  List _imagesList = [];
  List<String> _images;

  TextEditingController _supplyStartDateTimeInput;
  TextEditingController _supplyCloseDateTimeInput;
  TextEditingController _orderCloseDateTimeInput;
  TextEditingController _dishAgeGroup;
  TextEditingController _dishItemColor;

  bool _isLocalSelected = false;
  bool _isGlobalSelected = false;

  @override
  void initState() {
    super.initState();
    item = widget.itemData;
    
    _imagesList = item.images;

    _isLocalSelected = item.servingArea == 'local' ? true : false;
    _isGlobalSelected = item.servingArea == 'global' ? true : false;
    _isHomeDelivery = item.isHomeDelivery == 'false' ? 'false' : 'true';
    _getUserData();
  }

  final _updateitemFormKey = GlobalKey<FormState>();
  String _message;
  List<String> _priceTypeList = [
    'Per Unit',
    'Per Box',
    'Per Piece',
    'Per Dozen',
    'Per Half Dozen'
  ];
  List<String> _unitType = ['gm', 'kg', 'lb', 'ml', 'litre'];
  List<String> _publish = ['Published', 'Un-Published'];
  bool _loading = false;
  String _itemName;
  // String itemMRP;
  String _selectedPriceType;

  int _localServeCount = 0;
  int _globalServeCount = 0;
  String _weightInOneServing;
  String _selectedUnitType;
  String _ageGroup;
  String _itemColor;
  String _itemSupplyStartDateTime = '';
  String _itemSupplyCloseDateTime = '';
  Address _supplyLocation;
  String _description;
  String publishStatus;
  String itemMRP;
  String sellingPrice;

  String selectedUnit;
  String _isHomeDelivery;
  String _deliveryCharge;
  String _deliveryDistance;

  var format = DateFormat("h:mma, dd MMMM yyyy");
  DateTime selectedOrderCloseTime;
  DateTime selectedSupplyStartTime;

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
      _getImageUrl();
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

  var _countController = TextEditingController();
  double itemCount;
  TextFormField _buildItemCountInput(ThemeData theme) {
    return TextFormField(
      initialValue: item.servingCount.toString(),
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
        hintTextStr: 'Count'.tr(),
        labelTextStr: 'Count'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          itemCount = double.parse(value);
        });
      },
    );
  }

  //calculate total item quantity local + global
  int _calculateTotal() {
    if (_localServeCount == null) {
      _localServeCount = 0;
    }
    if (_globalServeCount == null) {
      _globalServeCount = 0;
    }
    return _localServeCount + _globalServeCount;
  }

  //pick gallery image
  Future<void> _pickGalleryImage() async {
    ImagePicker picker = ImagePicker();
    try {
      final pickedImage = await picker.getImage(source: ImageSource.gallery);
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
                      'UPLOAD item IMAGES',
                      style: theme.textTheme.bodyText1
                          .copyWith(color: Colors.white),
                    ).tr(),
                  ),
                ),
                SizedBox(height: 10.0),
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
              ],
            ),
          ),
        );
      },
    );
  }

  TextFormField _builditemNameInput(ThemeData theme) {
    return TextFormField(
      initialValue: item.productName,
      maxLength: 50,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the item name'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Item Name'.tr(),
        labelTextStr: 'Item Name'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _itemName = value;
        });
      },
    );
  }

  TextFormField _builditemPriceInput(ThemeData theme) {
    return TextFormField(
      initialValue: item.price,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter the Selling Price'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
          hintTextStr: 'Selling Price'.tr(),
          labelTextStr: 'Selling Price'.tr(),
          prefixText: '${item?.currency} '),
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
          hintTextStr: 'Item MRP'.tr(),
          labelTextStr: 'Item MRP'.tr(),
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

  DropdownButtonFormField<String> _buildPriceTypeDropDownInput(
      ThemeData theme) {
    return DropdownButtonFormField(
      value: item.dishPriceType,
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
      initialValue: item.servingCount.toString(),
      validator: (value) {
        if (_isLocalSelected == true) {
          if (value.isEmpty || value == '0') {
            return 'Required'.tr();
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
      initialValue: item.servingCount.toString(),
      validator: (value) {
        if (_isGlobalSelected == true) {
          if (value.isEmpty || value == '0') {
            return 'Required'.tr();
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
      initialValue: item.dishWeight,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter serving weight'.tr();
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
      value: item.unitType.tr(),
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


  DropdownButtonFormField _buildSupplyLocationDropdownInput(ThemeData theme) {
    Address selectedAddress;
    if (_userData != null) {
      selectedAddress = _userData.addresses.singleWhere(
          (element) => element.addressId == item.pickUpLocationId,
          orElse: () => null);
    }

    return DropdownButtonFormField<Address>(
      isExpanded: true,
      hint: Text('Select Pickup Location').tr(),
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
      value: selectedAddress,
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
    return TextFormField(
      initialValue: item.description,
      maxLines: 4,
      style: theme.textTheme.bodyText1,
      validator: (value) {
        if (value.isEmpty) {
          return 'Please enter a item description'.tr();
        }
        return null;
      },
      decoration: InputStyle.textFieldStyle(
        hintTextStr: 'Description'.tr(),
        labelTextStr: 'Description'.tr(),
      ),
      onSaved: (value) {
        setState(() {
          _description = value;
        });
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
            color: _isVeg ? Colors.black45 : theme.primaryColor,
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

  TextFormField _buildDeliveryPriceInput(ThemeData theme) {
    return TextFormField(
      initialValue: item.deliveryCharge,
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
      initialValue: item.deliveryDistance,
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

  //This is the final post body to be sent
  Future<Map> _postBody() async {
    var servingCount;

    if (item.servingArea == 'global') {
      servingCount = _globalServeCount;
    } else {
      servingCount = _localServeCount;
    }

    double itemPriceWithCommission = ((int.parse(itemMRP) *
                context.read<GstAndCommissionProvider>().commission) /
            100) +
        int.parse(itemMRP);

    Map postBody = {
      "productOfferingId": item.productOfferingId,
      'userId': item.userId,
      'phoneNumber': item.phoneNumber,
      "productStatus": item.productStatus,
      'productName': _itemName,
      'price': itemMRP,
      'priceWithCommission': itemPriceWithCommission.toString(),
      'itemPriceType': _selectedPriceType,
      'servingArea': item.servingArea,
      'servingCount': itemCount,
      'itemWeight': _weightInOneServing,
      'unitType': _selectedUnitType,
      'orderCloseDateTime': "N/A",
      'itemSupplyStartDateTime': "N/A",
      'itemSupplyCloseDateTime': "N/A",
      'pickUpLocationId': _supplyLocation.addressId.toString(),
      'supplyLocation': _supplyLocation.address.toString(),
      'description': _description,
      'foodType': "N/A",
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

  void _updateitem() async {
    setState(() {
      _loading = true;
    });
    Map postBody = await _postBody();
    DishModel updateditem =
        await Dish().update(postBody: postBody, dishId: item.productOfferingId);
    if (updateditem != null) {
      setState(() {
        _loading = false;
        _message = '';
      });
      Navigator.pop(context, updateditem);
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
                data == 'Published' ? 'Activate My item' : 'Save My item',
                style: theme.textTheme.bodyText1,
              ),
            ),
          )
          .toList(),
      value: item.publishStatus,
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

  LargeButton _buildSubmitButton() {
    return LargeButton(
      onPressed: () async {
        if (_updateitemFormKey.currentState.validate()) {
          _updateitemFormKey.currentState.save();

          _updateitem();
        } else {
          setState(() {
            _message = 'Please fill the required details';
          });
        }
      },
      text: 'UPDATE ITEM'.tr(),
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
    if (widget.itemData != null) {
      ProvideImage provideImage = ProvideImage();
      if (_imagesList.length > 0) {
        List<String> urls = await provideImage.getImageUrlList(_imagesList);
        setState(() {
          _images = urls;
          _loading = false;
        });
      }
      setState(() => _loading = false);
    }
  }

  String totalPriceWithCommission(String itemPrice, commission) {
    if (itemPrice != '') {
      var total =
          ((int.parse(itemPrice) * commission) / 100) + int.parse(itemPrice);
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
    final double commission = context.watch<GstAndCommissionProvider>().commission;
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Menu Item'),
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
              padding: EdgeInsets.all(20.0),
              child: Form(
                key: _updateitemFormKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _builditemNameInput(theme),
                    _buildItemCountInput(theme),
                    SizedBox(height: 20.0),
                    if (itemMRP != null)
                      Text(
                        'Total Price:'.tr() +
                            ' ${item?.currency} ${totalPriceWithCommission(itemMRP, commission)}',
                        style: theme.textTheme.bodyText1,
                      ),
                    SizedBox(height: 5.0),
                    Row(
                      children: [
                        Expanded(
                          child: _builditemPriceInput(theme),
                        ),
                        SizedBox(width: 10.0),
                        SizedBox(
                          width: 150.0,
                          child: _buildPriceTypeDropDownInput(theme),
                        )
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _buildItemMRPInput(theme),
                        ),
                        SizedBox(width: 10.0),
                        SizedBox(
                          width: 150.0,
                          child: _buildPriceTypeDropDownInput(theme),
                        )
                      ],
                    ),
                    SizedBox(height: 30.0),
                    // Text(
                    //   'Total Serving Count: ${_calculateTotal()}',
                    //   style: theme.textTheme.bodyText1,
                    // ),
                    // SizedBox(height: 20.0),
                    // Row(
                    //   children: [
                    //     item.servingArea == 'local'
                    //         ? Expanded(
                    //             child: Row(
                    //               children: [
                    //                 IconButton(
                    //                   icon: Padding(
                    //                     padding: EdgeInsets.only(bottom: 3.0),
                    //                     child: Icon(
                    //                       Icons.check_circle,
                    //                       color: (_isLocalSelected == true)
                    //                           ? kChefPrimaryColor
                    //                           : Colors.black45,
                    //                     ),
                    //                   ),
                    //                   onPressed: _toggleIsLocal,
                    //                 ),
                    //                 SizedBox(height: 10.0),
                    //                 Text(
                    //                   'My Clients',
                    //                   style: kInputTextStyle,
                    //                 ),
                    //                 SizedBox(width: 20.0),
                    //                 Expanded(
                    //                   child: Container(
                    //                     child: _buildLocalServeInput(),
                    //                   ),
                    //                 )
                    //               ],
                    //             ),
                    //           )
                    //         : Container(),
                    //     item.servingArea == 'global'
                    //         ? Expanded(
                    //             child: Row(
                    //               children: [
                    //                 IconButton(
                    //                   onPressed: () {},
                    //                   icon: Padding(
                    //                     padding: EdgeInsets.only(bottom: 3.0),
                    //                     child: Icon(
                    //                       Icons.check_circle,
                    //                       color: (_isGlobalSelected == true)
                    //                           ? kChefPrimaryColor
                    //                           : Colors.black45,
                    //                     ),
                    //                   ),
                    //                 ),
                    //                 SizedBox(height: 10.0),
                    //                 Text(
                    //                   'All Users',
                    //                   style: kInputTextStyle,
                    //                 ),
                    //                 SizedBox(width: 20.0),
                    //                 Expanded(
                    //                   child: Container(
                    //                     child: _buildGlobalServeInput(),
                    //                   ),
                    //                 )
                    //               ],
                    //             ),
                    //           )
                    //         : Container(),
                    //   ],
                    // ),
                    // SizedBox(height: 15.0),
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
                    // SizedBox(height: 10.0),
                    // _buildOrderCloseDateTime(context, theme),
                    // SizedBox(height: 10.0),
                    // _builditemSupplyStartDateTime(context, theme),
                    // SizedBox(height: 10.0),
                    // _builditemSupplyCloseDateTime(context, theme),
                    SizedBox(height: 30.0),
                    Text(
                      'Select Supply Location:',
                      style: kInputTextStyle,
                    ),
                    SizedBox(height: 10.0),
                    _buildSupplyLocationDropdownInput(theme),
                    SizedBox(height: 20.0),
                    _buildItemColor(theme),
                    _buildAgeGroup(theme),
                    _buildDescriptionInput(theme),
                    // SizedBox(height: 10.0),
                    // _buildVegNonVegToggle(theme),
                    SizedBox(height: 20.0),
                    Text(
                      'ADD item IMAGES',
                      style: theme.textTheme.bodyText1,
                    ),
                    Text(
                      'Upload clear images taken under good lighting.',
                      style: theme.textTheme.headline3
                          .copyWith(color: Color.fromRGBO(147, 159, 174, 1)),
                    ),
                    SizedBox(height: 20.0),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: _images != null
                          ? Row(
                              children: List.generate(
                                  _images.length,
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
                                                imageUrl: _images[index],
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
                          : SizedBox(),
                    ),
                    GestureDetector(
                      onTap: () {
                        _showUploadImageOptions(theme);
                      },
                      child: UploadBox(
                        height: 80.0,
                      ),
                    ),
                    SizedBox(height: 20.0),
                    // _buildHomeDeliveryCheckBox(theme),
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
                      child: _buildSubmitButton(),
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
          ),
        ),
      ),
    );
  }
}
