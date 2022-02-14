import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:provider/provider.dart';
import 'package:foodapp_master/providers/customer_data_provider.dart';
import 'package:foodapp_master/components/small_chip.dart';
import 'package:foodapp_master/utilities/address_pick_map.dart';
import 'package:foodapp_master/services/user_account.dart';
import 'package:toast/toast.dart';
import 'package:modal_progress_hud/modal_progress_hud.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';

class CustomerDeliveryAddresses extends StatefulWidget {
  @override
  _CustomerDeliveryAddressesState createState() =>
      _CustomerDeliveryAddressesState();
}

class _CustomerDeliveryAddressesState extends State<CustomerDeliveryAddresses> {
  bool _loading = false;

  void _addDeliveryAddress(BuildContext context, Map customerData,
      CustomerDataProvider customerProvider) async {
    String customerId = PreferenceUtils.getString('customerId');
    List<Map> addressList = [];
    PickedAddressData newAddress = await pickAddress(context, customerData);
    if (newAddress.address != '') {
      if (customerData['deliveryAddresses'] != null &&
          customerData['deliveryAddresses'] != []) {
        //2nd time add address case
        List<Map> oldDeliveryAddressList = [];
        List<String> oldDeliveryAddressListOfStrings = [];
        for(Map address in customerData['deliveryAddresses']){
          var str = address['address'].toString().replaceAll(" ","");
          str = str.toString().replaceAll(",", "");
          str = str.toUpperCase();
          oldDeliveryAddressListOfStrings.add(str);
        }
        print("oldDeliveryAddressListOfStrings $oldDeliveryAddressListOfStrings");
        var address = newAddress.address.replaceAll(" ","");
        address = address.replaceAll(",", "");
        address = address.toUpperCase();
        print("address without comma and spaces $address");

        if(!oldDeliveryAddressListOfStrings.contains(address)){
          for (Map address in customerData['deliveryAddresses']) {
            address['isDefault'] = 'false';
            oldDeliveryAddressList.add(address);
          }

          Map newPickedAddress = {
            'address': newAddress.address,
            'isDefault': 'true',
            'geoCode': {
              'lat': newAddress.lat,
              'long': newAddress.long,
            },
            'createdOn': DateTime.now().toIso8601String()
          };
          addressList.add(newPickedAddress);
          addressList = addressList + oldDeliveryAddressList;
          setState(() {
            _loading = true;
          });
          bool addAddress = await UserAccount()
              .addDeliveryAddress(addressList: addressList, userId: customerId);
          setState(() {
            _loading = false;
          });
          if (addAddress) {
            Toast.show('Address was added successfully', context,
                duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
            customerProvider.getUserData();
          }
        }else{
          Toast.show('Duplicate Address', context,
              duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
          customerProvider.getUserData();
        }
      } else {//first time address add case
        addressList = [
          {
            'address': newAddress.address,
            'isDefault': 'true',
            'geoCode': {
              'lat': newAddress.lat,
              'long': newAddress.long,
            },
            'createdOn': DateTime.now().toIso8601String()
          }
        ];
        setState(() {
          _loading = true;
        });
        bool addAddress = await UserAccount()
            .addDeliveryAddress(addressList: addressList, userId: customerId);
        setState(() {
          _loading = false;
        });
        if (addAddress) {
          Toast.show('Address was added successfully', context,
              duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
          customerProvider.getUserData();
        }
      }
    } //if newAddress.address != '' end bracket
  }//function end bracket

  void _deleteAddress(CustomerDataProvider customerProvider, int index) async {
    String customerId = PreferenceUtils.getString('customerId');

    List<Map> oldDeliveryAddressList = [];

    for (Map address in customerProvider.customerData['deliveryAddresses']) {
      oldDeliveryAddressList.add(address);
    }

    try {
      oldDeliveryAddressList.removeAt(index);
    } catch (e) {
      print(e);
    }

    setState(() {
      _loading = true;
    });
    bool deleteAddress = await UserAccount().addDeliveryAddress(
        addressList: oldDeliveryAddressList, userId: customerId);

    if (deleteAddress) {
      Toast.show('Address was deleted successfully'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
      customerProvider.getUserData();
      setState(() {
        _loading = false;
      });
    } else {
      Toast.show('Something went wrong, please try again'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.red);
      setState(() {
        _loading = false;
      });
    }
  }

  Future<void> _confirmDeleteDialog(
      CustomerDataProvider customerData, int index) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false, // user must tap button!
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Please select delete to remove the address').tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel').tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Delete').tr(),
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAddress(customerData, index);
              },
            ),
          ],
        );
      },
    );
  }

  void _setDefaultAddress(
      CustomerDataProvider customerProvider, String createdOn) async {
    String customerId = PreferenceUtils.getString('customerId');

    List<Map> oldDeliveryAddressList = [];

    for (Map address in customerProvider.customerData['deliveryAddresses']) {
      if (createdOn == address['createdOn']) {
        address['isDefault'] = 'true';
      } else {
        address['isDefault'] = 'false';
      }
      oldDeliveryAddressList.add(address);
    }

    setState(() {
      _loading = true;
    });
    bool setDefaultAddress = await UserAccount().addDeliveryAddress(
        addressList: oldDeliveryAddressList, userId: customerId);

    if (setDefaultAddress) {
      Toast.show('Default address changed successfully'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.green);
      customerProvider.getUserData();
      setState(() {
        _loading = false;
      });
    } else {
      Toast.show('Something went wrong, please try again'.tr(), context,
          duration: Toast.LENGTH_LONG, backgroundColor: Colors.red);
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return ChangeNotifierProvider<CustomerDataProvider>(
      create: (context) => CustomerDataProvider(),
      child: Consumer<CustomerDataProvider>(
        builder: (context, customerData, _) {
          Map data = customerData.customerData;
          return Scaffold(
            appBar: AppBar(
              title: Text(
                'Delivery Addresses',
              ).tr(),
              actions: [
                IconButton(
                  onPressed: () {
                    _addDeliveryAddress(context, data, customerData);
                  },
                  icon: Icon(Icons.add),
                )
              ],
            ),
            body: data != null
                ? ModalProgressHUD(
                    inAsyncCall: _loading,
                    child: data['deliveryAddresses'] != null &&
                            data['deliveryAddresses'].length > 0
                        ? Container(
                            padding: EdgeInsets.only(top: 10.0),
                            child: ListView.separated(
                              separatorBuilder: (context, index) {
                                return Divider();
                              },
                              itemCount: data['deliveryAddresses'].length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  leading: Icon(Icons.location_on),
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['deliveryAddresses'][index]
                                            ['address'],
                                        style: theme.textTheme.bodyText1,
                                      ),
                                      SizedBox(height: 5.0),
                                      (data['deliveryAddresses'][index]
                                                  ['isDefault'] ==
                                              'true')
                                          ? Container(
                                              width: 50.0,
                                              child: SmallChip(
                                                label: 'Default',
                                                color: Colors.green,
                                              ),
                                            )
                                          : InkWell(
                                              onTap: () {
                                                var deliveryAddress =
                                                    data['deliveryAddresses']
                                                        [index];
                                                _setDefaultAddress(
                                                    customerData,
                                                    deliveryAddress[
                                                        'createdOn']);
                                              },
                                              child: Text(
                                                'SET DEFAULT',
                                                style: TextStyle(
                                                    fontSize: 13.0,
                                                    color: Colors.blue,
                                                    fontWeight:
                                                        FontWeight.w500),
                                              ).tr(),
                                            )
                                    ],
                                  ),
                                  trailing: (data['deliveryAddresses'][index]
                                              ['isDefault'] !=
                                          'true')
                                      ? IconButton(
                                          onPressed: () {
                                            _confirmDeleteDialog(
                                                customerData, index);
                                          },
                                          icon: Icon(
                                            Icons.delete,
                                            color: Colors.red,
                                          ),
                                        )
                                      : null,
                                );
                              },
                            ),
                          )
                        : Center(
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.map,
                                    size: screenSize.width * 0.25,
                                    color: Colors.grey.shade500,
                                  ),
                                  Text(
                                    'Opps... No addresses found, please add a new one',
                                    style: theme.textTheme.headline3
                                        .copyWith(color: kLightColor),
                                  ).tr(),
                                ],
                              ),
                            ),
                          ),
                  )
                : Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
