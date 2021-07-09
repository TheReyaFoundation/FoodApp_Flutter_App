// To parse this JSON data, do
//
//     final userModel = userModelFromJson(jsonString);

import 'dart:convert';

UserModel userModelFromJson(String str) => UserModel.fromJson(json.decode(str));

String userModelToJson(UserModel data) => json.encode(data.toJson());

class UserModel {
  UserModel({
    this.user,
  });

  User user;

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        user: User.fromJson(json["User"]),
      );

  Map<String, dynamic> toJson() => {
        "User": user.toJson(),
      };
}

class User {
  User({
    this.phoneNumber,
    this.userType,
    this.pincode,
    this.documentType,
    this.otpValue,
    this.ifscCode,
    this.bankname,
    this.createdAt,
    this.address,
    this.referralCode,
    this.fullName,
    this.email,
    this.country,
    this.accountNumber,
    this.profileImage,
    this.videos,
    this.requestType,
    this.userId,
    this.appId,
    this.userStatus,
    this.document,
    this.type,
    this.street,
    this.addresses,
    this.state,
    this.joinedConsumerIds,
    this.joinedProviderIds,
    this.currency,
    this.banks,
    this.userState,
  });

  String phoneNumber;
  String userType;
  String pincode;
  String documentType;
  String otpValue;
  String ifscCode;
  String bankname;
  DateTime createdAt;
  String address;
  String referralCode;
  String fullName;
  String email;
  String country;
  String accountNumber;
  String profileImage;
  List<String> videos;
  String requestType;
  String userId;
  String appId;
  String userStatus;
  String document;
  String type;
  String street;
  List<Address> addresses;
  String state;
  List<String> joinedConsumerIds;
  List<String> joinedProviderIds;
  String currency;
  var banks;
  String userState;

  factory User.fromJson(Map<String, dynamic> json) => User(
        phoneNumber: json["phoneNumber"] ?? '',
        userType: json["userType"] ?? '',
        pincode: json["pincode"] ?? '',
        documentType: json["documentType"] ?? '',
        otpValue: json["otpValue"] ?? '',
        ifscCode: json["ifsc_code"] ?? '',
        bankname: json["bankname"] ?? '',
        createdAt: DateTime.parse(json["createdAt"]) ?? '',
        address: json["address"] ?? '',
        referralCode: json["referralCode"] ?? '',
        fullName: json["fullName"] ?? '',
        email: json["email"] ?? '',
        country: json["country"] ?? '',
        accountNumber: json["accountNumber"] ?? '',
        profileImage: json["profileImage"] ?? '',
        videos: json["videos"] != null
            ? List<String>.from(json["videos"].map((x) => x))
            : [],
        requestType: json["requestType"] ?? '',
        userId: json["userId"] ?? '',
        appId: json["appId"] ?? '',
        userStatus: json["userStatus"] ?? '',
        document: json["document"] ?? '',
        type: json["type"] ?? '',
        street: json["street"] ?? '',
        addresses: json["addresses"] != null?List<Address>.from(
            json["addresses"].map((x) => Address.fromJson(x))):null,//changed
        state: json["'state"] ?? '',
        joinedConsumerIds: json["joinedConsumerIds"] != null
            ? List<String>.from(json["joinedConsumerIds"].map((x) => x))
            : [],
        joinedProviderIds: json["joinedProviderIds"] != null
            ? List<String>.from(json["joinedProviderIds"].map((x) => x))
            : [],
        currency: json["currency"] ?? '',
        banks: json["banks"] ?? '',
        userState: json["userState"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "phoneNumber": phoneNumber,
        "userType": userType,
        "pincode": pincode,
        "documentType": documentType,
        "otpValue": otpValue,
        "ifsc_code": ifscCode,
        "bankname": bankname,
        "createdAt": createdAt.toIso8601String(),
        "address": address,
        "referralCode": referralCode,
        "fullName": fullName,
        "email": email,
        "country": country,
        "accountNumber": accountNumber,
        "profileImage": profileImage,
        "requestType": requestType,
        "userId": userId,
        "appId": appId,
        "userStatus": userStatus,
        "document": document,
        "type": type,
        "street": street,
        "addresses": List<dynamic>.from(addresses.map((x) => x.toJson())),
        "state": state,
        "joinedProviderIds": joinedProviderIds,
        "joinedConsumerIds": joinedConsumerIds,
        "currency": currency,
        'banks': banks,
        "userState": userState,
      };
}

class Address {
  Address({
    this.addressId,
    this.address,
    this.pickupLocation,
  });

  String addressId;
  String address;
  PickupLocation pickupLocation;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        addressId: json["address_id"],
        address: json["address"],
        pickupLocation: PickupLocation.fromJson(json["pickupLocation"]),
      );

  Map<String, dynamic> toJson() => {
        "address_id": addressId,
        "address": address,
        "pickupLocation": pickupLocation.toJson(),
      };
}

class PickupLocation {
  PickupLocation({
    this.long,
    this.lat,
  });

  String long;
  String lat;

  factory PickupLocation.fromJson(Map<String, dynamic> json) => PickupLocation(
        long: json["Long"],
        lat: json["Lat"],
      );

  Map<String, dynamic> toJson() => {
        "Long": long,
        "Lat": lat,
      };
}
