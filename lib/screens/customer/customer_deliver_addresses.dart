import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:provider/provider.dart';

import '../../components/small_chip.dart';
import '../../providers/customer_data_provider.dart';
import '../../services/user_account.dart';
import '../../utilities/address_pick_map.dart';
import '../../utilities/constants.dart';
import '../../utilities/shared_pref/shared_pref_util.dart';

class CustomerDeliveryAddresses extends StatefulWidget {
  CustomerDeliveryAddresses({super.key, required this.isFromCart});
  bool isFromCart;

  @override
  State<CustomerDeliveryAddresses> createState() =>
      _CustomerDeliveryAddressesState();
}

class _CustomerDeliveryAddressesState extends State<CustomerDeliveryAddresses> {
  bool _loading = false;

  void _addDeliveryAddress(
      BuildContext context,
      Map<String, dynamic> customerData,
      CustomerDataProvider customerProvider) async {
    String? customerId = PreferenceUtils.getString('customerId');
    List<Map> addressList = [];
    PickedAddressData? newAddress = await pickAddress(context, customerData);
    if (newAddress != null &&
        newAddress.address != null &&
        newAddress.address != '') {
      if (customerData['deliveryAddresses'] != null &&
          customerData['deliveryAddresses'] != []) {
        //2nd time add address case
        List<Map> oldDeliveryAddressList = [];
        List<String> oldDeliveryAddressListOfStrings = [];
        for (Map address in customerData['deliveryAddresses']) {
          var str = address['address'].toString().replaceAll(" ", "");
          str = str.toString().replaceAll(",", "");
          str = str.toUpperCase();
          oldDeliveryAddressListOfStrings.add(str);
        }
        // // // print("oldDeliveryAddressListOfStrings $oldDeliveryAddressListOfStrings");
        var address = newAddress.address.replaceAll(" ", "");
        address = address.replaceAll(",", "");
        address = address.toUpperCase();
        // // // print("address without comma and spaces $address");

        if (!oldDeliveryAddressListOfStrings.contains(address)) {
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
          if (customerId != null) {
            bool addAddress = await UserAccount().addDeliveryAddress(
                addressList: addressList, userId: customerId);
            setState(() {
              _loading = false;
            });
            if (addAddress) {
              Fluttertoast.showToast(
                  msg: 'Address was added successfully',
                  toastLength: Toast.LENGTH_LONG,
                  backgroundColor: Colors.green);
              customerProvider.getUserData();
              if (widget.isFromCart == true) {
                Future.delayed(const Duration(seconds: 2), () {
                  Navigator.pop(context, true);
                });
              }
            }
          }
        } else {
          Fluttertoast.showToast(
              msg: 'Duplicate Address',
              toastLength: Toast.LENGTH_LONG,
              backgroundColor: Colors.green);
          customerProvider.getUserData();
        }
      } else {
        //first time address add case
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
        if (customerId != null) {
          bool addAddress = await UserAccount()
              .addDeliveryAddress(addressList: addressList, userId: customerId);
          setState(() {
            _loading = false;
          });
          if (addAddress) {
            Fluttertoast.showToast(
                msg: 'Address was added successfully',
                toastLength: Toast.LENGTH_LONG,
                backgroundColor: Colors.green);
            customerProvider.getUserData();
            if (widget.isFromCart == true) {
                Future.delayed(const Duration(seconds: 2), () {
                  Navigator.pop(context, true);
                });
              }
          }
        }
      }
    } //if newAddress.address != '' end bracket
  } //function end bracket

  void _deleteAddress(CustomerDataProvider customerProvider, int index) async {
    String? customerId = PreferenceUtils.getString('customerId');

    List<Map> oldDeliveryAddressList = [];

    for (Map address in customerProvider.customerData['deliveryAddresses']) {
      oldDeliveryAddressList.add(address);
    }

    try {
      oldDeliveryAddressList.removeAt(index);
    } catch (e) {
      // // // print(e);
    }

    setState(() {
      _loading = true;
    });
    if (customerId != null) {
      bool deleteAddress = await UserAccount().addDeliveryAddress(
          addressList: oldDeliveryAddressList, userId: customerId);

      if (deleteAddress) {
        Fluttertoast.showToast(
            msg: 'Address was deleted successfully'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.green);
        customerProvider.getUserData();
        setState(() {
          _loading = false;
        });
      } else {
        Fluttertoast.showToast(
            msg: 'Something went wrong, please try again'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red);
        setState(() {
          _loading = false;
        });
      }
    } else {
      Fluttertoast.showToast(
          msg: 'Something went wrong, please try again'.tr(),
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red);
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
          title: const Text('Are you sure?').tr(),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                const Text('Please select delete to remove the address').tr(),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel').tr(),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: const Text('Delete').tr(),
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
    String? customerId = PreferenceUtils.getString('customerId');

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
    if (customerId != null) {
      bool setDefaultAddress = await UserAccount().addDeliveryAddress(
          addressList: oldDeliveryAddressList, userId: customerId);

      if (setDefaultAddress) {
        Fluttertoast.showToast(
            msg: 'Default address changed successfully'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.green);
        customerProvider.getUserData();
        setState(() {
          _loading = false;
        });
      } else {
        Fluttertoast.showToast(
            msg: 'Something went wrong, please try again'.tr(),
            toastLength: Toast.LENGTH_LONG,
            backgroundColor: Colors.red);
        setState(() {
          _loading = false;
        });
      }
    } else {
      Fluttertoast.showToast(
          msg: 'Something went wrong, please try again'.tr(),
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red);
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
          Map<String, dynamic>? data = customerData.customerData;
          return Scaffold(
            appBar: AppBar(
              title: const Text(
                'Delivery Addresses',
              ).tr(),
              actions: [
                IconButton(
                  onPressed: () {
                    if (data != null) {
                      _addDeliveryAddress(context, data, customerData);
                    }
                  },
                  icon: const Icon(Icons.add),
                )
              ],
            ),
            body: data != null
                ? ModalProgressHUD(
                    inAsyncCall: _loading,
                    child: data['deliveryAddresses'] != null &&
                            data['deliveryAddresses'].length > 0
                        ? Container(
                            padding: const EdgeInsets.only(top: 10.0),
                            child: ListView.separated(
                              separatorBuilder: (context, index) {
                                return const Divider();
                              },
                              itemCount: data['deliveryAddresses'].length,
                              itemBuilder: (context, index) {
                                return ListTile(
                                  leading: const Icon(Icons.location_on),
                                  title: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        data['deliveryAddresses'][index]
                                            ['address'],
                                        style: theme.textTheme.bodyText1,
                                      ),
                                      const SizedBox(height: 5.0),
                                      (data['deliveryAddresses'][index]
                                                  ['isDefault'] ==
                                              'true')
                                          ? const SizedBox(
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
                                              child: const Text(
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
                                          icon: const Icon(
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
                                    style: theme.textTheme.headline3!
                                        .copyWith(color: kLightColor),
                                  ).tr(),
                                ],
                              ),
                            ),
                          ),
                  )
                : const Center(child: CircularProgressIndicator()),
          );
        },
      ),
    );
  }
}
