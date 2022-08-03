// To parse this JSON data, do
//
//     final orderModel = orderModelFromJson(jsonString);

import 'dart:convert';

OrderModel orderModelFromJson(String str) =>
    OrderModel.fromJson(json.decode(str));

String orderModelToJson(OrderModel data) => json.encode(data.toJson());

class OrderModel {
  OrderModel({
    required this.currency,
    required this.orderStatus,
    required this.products,
    required this.userId,
    required this.orderId,
    required this.status,
    required this.createdAt,
    required this.createdOn,
    required this.amount,
    required this.userOrderId,
    required this.razorpayOrderId,
  });

  String currency;
  String orderStatus;
  Products products;
  String userId;
  String orderId;
  String status;
  DateTime createdAt;
  double amount;
  String userOrderId;
  String razorpayOrderId;
  String createdOn;

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        currency: json["currency"],
        orderStatus: json["orderStatus"],
        products: Products.fromJson(json["products"]),
        userId: json["userId"],
        orderId: json["orderId"],
        status: json["status"],
        createdAt: DateTime.parse(json["createdAt"]),
        amount: json["amount"].toDouble(),
        userOrderId: json["userOrderId"],
        razorpayOrderId: json["razorpayOrderId"],
        createdOn: json["createdOn"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "currency": currency,
        "orderStatus": orderStatus,
        "products": products.toJson(),
        "userId": userId,
        "orderId": orderId,
        "status": status,
        "createdAt":
            "${createdAt.year.toString().padLeft(4, '0')}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}",
        "amount": amount,
        "userOrderId": userOrderId,
        "razorpayOrderId": razorpayOrderId,
        "createdOn": createdOn,
      };
}

class Products {
  Products();

  factory Products.fromJson(Map<String, dynamic> json) => Products();

  Map<String, dynamic> toJson() => {};
}
