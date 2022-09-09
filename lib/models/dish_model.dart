// To parse this JSON data, do
//
//     final dishModel = dishModelFromJson(jsonString);

import 'dart:convert';

DishModel dishModelFromJson(String str) => DishModel.fromJson(json.decode(str));

String dishModelToJson(DishModel data) => json.encode(data.toJson());

class DishModel {
  DishModel({
    required this.phoneNumber,
    required this.servingArea,
    required this.pickupLocation,
    required this.productStatus,
    required this.supplyLocation,
    required this.unitType,
    required this.dishPriceType,
    this.orderCloseDateTime,
    required this.dishSupplyCloseDateTime,
    required this.userId,
    required this.dishWeight,
    required this.images,
    required this.foodType,
    required this.description,
    required this.price,
    this.priceWithCommission,
    required this.dishSupplyStartDateTime,
    required this.productOfferingId,
    required this.servingCount,
    required this.productName,
    required this.createdAt,
    this.pickUpLocationId,
    this.publishStatus,
    this.totalQuantitySold,
    this.pickedQuantity,
    this.currency,
    this.deliveryCharge,
    this.deliveryDistance,
    this.isHomeDelivery,
  });

  String phoneNumber;
  String servingArea;
  PickupLocation pickupLocation;
  String productStatus;
  String supplyLocation;
  String unitType;
  String dishPriceType;
  String? orderCloseDateTime;
  String dishSupplyCloseDateTime;
  String userId;
  String dishWeight;
  List<String> images;
  String foodType;
  String description;
  String price;
  var totalQuantitySold;
  String? priceWithCommission;
  String dishSupplyStartDateTime;
  String productOfferingId;
  int servingCount;
  String productName;
  DateTime createdAt;
  String? pickUpLocationId;
  String? publishStatus;
  int? pickedQuantity;
  String? currency;
  String? deliveryCharge;
  String? deliveryDistance;
  String? isHomeDelivery;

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
        images: List<String>.from(json["images"].map((x) => x)),
        foodType: json["foodType"] ?? '',
        description: json["description"] ?? '',
        price: json["price"] ?? '',
        priceWithCommission: json["priceWithCommission"] ?? '',
        dishSupplyStartDateTime: json["dishSupplyStartDateTime"] ?? '',
        productOfferingId: json["productOfferingId"] ?? '',
        servingCount: int.parse(json["servingCount"].toString()) ?? 0,
        productName: json["productName"] ?? '',
        createdAt: DateTime.parse(json["createdAt"]),
        pickUpLocationId: json["pickUpLocationId"] ?? '',
        publishStatus: json["publishStatus"] ?? '',
        orderCloseDateTime: json["orderCloseDateTime"] ?? '',
        totalQuantitySold: json["totalQuantitySold"] ?? '',
        pickedQuantity: json["pickedQuantity"] ?? 0,
        currency: json["currency"],
        isHomeDelivery: json["isHomeDelivery"] ?? 'false',
        deliveryCharge: json["deliveryCharge"] ?? '0',
        deliveryDistance: json['deliveryDistance'] ?? '0',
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
      };
}

class PickupLocation {
  PickupLocation({
    required this.long,
    required this.lat,
  });

  String long;
  String lat;

  factory PickupLocation.fromJson(Map<String, dynamic> json) => PickupLocation(
        long: json["Long"].toString(),
        lat: json["Lat"].toString(),
      );

  Map<String, dynamic> toJson() => {
        "Long": long,
        "Lat": lat,
      };
}
