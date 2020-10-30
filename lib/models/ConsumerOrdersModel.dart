// To parse this JSON data, do
//
//     final consumerOrders = consumerOrdersFromJson(jsonString);

import 'dart:convert';

CustomerOrders consumerOrdersFromJson(String str) =>
    CustomerOrders.fromJson(json.decode(str));

String consumerOrdersToJson(CustomerOrders data) => json.encode(data.toJson());

class CustomerOrders {
  CustomerOrders({
    this.message,
    this.orders,
  });

  String message;
  List<Order> orders;

  factory CustomerOrders.fromJson(Map<String, dynamic> json) => CustomerOrders(
        message: json["message"],
        orders: List<Order>.from(json["orders"].map((x) => Order.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "orders": List<dynamic>.from(orders.map((x) => x.toJson())),
      };
}

class Order {
  Order({
    this.currency,
    this.orderStatus,
    this.products,
    this.userId,
    this.orderId,
    this.status,
    this.createdAt,
    this.amount,
    this.razorpayOrderId,
    this.userOrderId,
  });

  String currency;
  String orderStatus;
  Map<String, Map<String, Product>> products;
  String userId;
  String orderId;
  String status;
  DateTime createdAt;
  int amount;
  String razorpayOrderId;
  String userOrderId;

  factory Order.fromJson(Map<String, dynamic> json) => Order(
        currency: json["currency"] ?? '',
        orderStatus: json["orderStatus"] ?? '',
        products: Map.from(json["products"]).map((k, v) =>
            MapEntry<String, Map<String, Product>>(
                k,
                Map.from(v).map((k, v) =>
                    MapEntry<String, Product>(k, Product.fromJson(v))))),
        userId: json["userId"] ?? '',
        orderId: json["orderId"] ?? '',
        status: json["status"] ?? '',
        createdAt: DateTime.parse(json["createdAt"]) ?? '',
        amount: json["amount"] ?? '',
        razorpayOrderId: json["razorpayOrderId"] ?? '',
        userOrderId: json["userOrderId"] ?? '',
      );

  Map<String, dynamic> toJson() => {
        "currency": currency,
        "orderStatus": orderStatus,
        "products": Map.from(products).map((k, v) => MapEntry<String, dynamic>(
            k,
            Map.from(v)
                .map((k, v) => MapEntry<String, dynamic>(k, v.toJson())))),
        "userId": userId,
        "orderId": orderId,
        "status": status,
        "createdAt":
            "${createdAt.year.toString().padLeft(4, '0')}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}",
        "amount": amount,
        "razorpayOrderId": razorpayOrderId,
        "userOrderId": userOrderId,
      };
}

class Product {
  Product({
    this.count,
    this.price,
  });

  int count;
  int price;

  factory Product.fromJson(Map<String, dynamic> json) => Product(
        count: json["count"],
        price: json["price"],
      );

  Map<String, dynamic> toJson() => {
        "count": count,
        "price": price,
      };
}
