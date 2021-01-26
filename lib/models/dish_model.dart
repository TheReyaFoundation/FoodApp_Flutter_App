// To parse this JSON data, do
//
//     final dishModel = dishModelFromJson(jsonString);

import 'dart:convert';

DishModel dishModelFromJson(String str) => DishModel.fromJson(json.decode(str));

String dishModelToJson(DishModel data) => json.encode(data.toJson());

class DishModel {
  DishModel({
    this.phoneNumber,
    this.servingArea,
    this.pickupLocation,
    this.productStatus,
    this.supplyLocation,
    this.unitType,
    this.dishPriceType,
    this.orderCloseDateTime,
    this.dishSupplyCloseDateTime,
    this.userId,
    this.dishWeight,
    this.images,
    this.foodType,
    this.description,
    this.itemColor,
    this.ageGroup,
    this.price,
    this.sellerName,
    this.priceWithCommission,
    this.dishSupplyStartDateTime,
    this.productOfferingId,
    this.servingCount,
    this.productName,
    this.createdAt,
    this.pickUpLocationId,
    this.publishStatus,
    this.totalQuantitySold,
    this.pickedQuantity,
    this.currency,
    this.deliveryCharge,
    this.deliveryDistance,
    this.sellingPrice,
    this.isCodAvailable,
    this.isHomeDelivery,
    this.appId
  });

  String phoneNumber;
  String servingArea;
  PickupLocation pickupLocation;
  String productStatus;
  String supplyLocation;
  String unitType;
  String dishPriceType;
  String orderCloseDateTime;
  String dishSupplyCloseDateTime;
  String userId;
  String dishWeight;
  List<String> images;
  String foodType;
  String description;
  String price;
  var totalQuantitySold;
  String priceWithCommission;
  String dishSupplyStartDateTime;
  String productOfferingId;
  dynamic servingCount;
  String sellingPrice;
  String productName;
  String ageGroup;
  String itemColor;
  String sellerName;
  DateTime createdAt;
  String pickUpLocationId;
  String publishStatus;
  int pickedQuantity;
  String currency;
  String deliveryCharge;
  String deliveryDistance;
  String isCodAvailable;
  String isHomeDelivery;
  String appId;

  factory DishModel.fromJson(Map<String, dynamic> json) => DishModel(
        phoneNumber: json["phoneNumber"] ?? '',
        servingArea: json["servingArea"] ?? '',
        pickupLocation: PickupLocation.fromJson(json["pickupLocation"]),
        productStatus: json["productStatus"] ?? '',
        supplyLocation: json["supplyLocation"] ?? '',
        unitType: json["unitType"] ?? '',
        dishPriceType: json["dishPriceType"] ?? '',
        dishSupplyCloseDateTime: json["dishSupplyCloseDateTime"] ?? '',
        userId: json["userId"] ?? '',
        dishWeight: json["dishWeight"] ?? '',
        images: List<String>.from(json["images"].map((x) => x)) ?? [],
        foodType: json["foodType"] ?? '',
        description: json["description"] ?? '',
        price: json["price"] ?? '',
        itemColor: json["itemColor"] ?? '',
        ageGroup: json["ageGroup"] ?? '',
        sellerName: json["sellerName"] ?? '',
        priceWithCommission: json["priceWithCommission"] ?? '',
        dishSupplyStartDateTime: json["dishSupplyStartDateTime"] ?? '',
        productOfferingId: json["productOfferingId"] ?? '',
        servingCount: json["servingCount"] ?? '',
        productName: json["productName"] ?? '',
        createdAt: DateTime.parse(json["createdAt"]) ?? '',
        pickUpLocationId: json["pickUpLocationId"] ?? '',
        publishStatus: json["publishStatus"] ?? '',
        orderCloseDateTime: json["orderCloseDateTime"] ?? '',
        totalQuantitySold: json["totalQuantitySold"] ?? '',
        pickedQuantity: json["pickedQuantity"] ?? 0,
        currency: json["currency"],
        isCodAvailable: json["isCodAvailable"],
        sellingPrice: json["sellingPrice"],
        isHomeDelivery: json["isHomeDelivery"] ?? 'false',
        deliveryCharge: json["deliveryCharge"] ?? '0',
        deliveryDistance: json['deliveryDistance'] ?? '0',
        appId: json['appId'],
      );

  Map<String, dynamic> toJson() => {
        "phoneNumber": phoneNumber,
        "servingArea": servingArea,
        "pickupLocation": pickupLocation.toJson(),
        "productStatus": productStatus,
        "supplyLocation": supplyLocation,
        "unitType": unitType,
        "dishPriceType": dishPriceType,
        "dishSupplyCloseDateTime": dishSupplyCloseDateTime,
        "userId": userId,
        "dishWeight": dishWeight,
        "images": List<dynamic>.from(images.map((x) => x)),
        "foodType": foodType,
        "description": description,
        "price": price,
        "priceWithCommission": priceWithCommission,
        "dishSupplyStartDateTime": dishSupplyStartDateTime,
        "productOfferingId": productOfferingId,
        "servingCount": servingCount,
        "productName": productName,
        "createdAt": createdAt.toIso8601String(),
        "pickUpLocationId": pickUpLocationId,
        "publishStatus": publishStatus,
        "orderCloseDateTime": orderCloseDateTime,
        "totalQuantitySold": totalQuantitySold,
        'pickedQuantity': pickedQuantity,
        "currency": currency,
        "isHomeDelivery": isHomeDelivery ?? 'false',
        "deliveryCharge": deliveryCharge ?? '',
        "deliveryDistance": deliveryDistance ?? '',
        "appId" : appId,
        "sellingPrice" : sellingPrice,
        "itemColor" : itemColor,
        "ageGroup" : ageGroup,
        "sellerName" : sellerName,
        "isCodAvailable" : isCodAvailable,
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
        long: json["Long"].toString() ?? '',
        lat: json["Lat"].toString() ?? '',
      );

  Map<String, dynamic> toJson() => {
        "Long": long,
        "Lat": lat,
      };
}
