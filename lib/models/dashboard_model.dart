// To parse this JSON data, do
//
//     final dashboardModel = dashboardModelFromJson(jsonString);

import 'dart:convert';

DashboardModel dashboardModelFromJson(String str) =>
    DashboardModel.fromJson(json.decode(str));

String dashboardModelToJson(DashboardModel data) => json.encode(data.toJson());

class DashboardModel {
  DashboardModel({
    this.message,
    this.providerOrderLists,
    this.totalEarningOfProvider,
    this.totalCountOfProductOfferingSoldByfProvider,
    this.totalProviderOrdersCount,
  });

  String message;
  ProviderOrderLists providerOrderLists;
  int totalEarningOfProvider;
  int totalCountOfProductOfferingSoldByfProvider;
  int totalProviderOrdersCount;

  factory DashboardModel.fromJson(Map<String, dynamic> json) => DashboardModel(
        message: json["message"],
        providerOrderLists:
            ProviderOrderLists.fromJson(json["providerOrderLists"]),
        totalEarningOfProvider: json["totalEarningOfProvider"],
        totalCountOfProductOfferingSoldByfProvider:
            json["totalCountOfProductOfferingSoldByfProvider"],
        totalProviderOrdersCount: json["totalProviderOrdersCount"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "providerOrderLists": providerOrderLists.toJson(),
        "totalEarningOfProvider": totalEarningOfProvider,
        "totalCountOfProductOfferingSoldByfProvider":
            totalCountOfProductOfferingSoldByfProvider,
        "totalProviderOrdersCount": totalProviderOrdersCount,
      };
}

class ProviderOrderLists {
  ProviderOrderLists({
    this.items,
    this.count,
    this.scannedCount,
  });

  List<dynamic> items;
  int count;
  int scannedCount;

  factory ProviderOrderLists.fromJson(Map<String, dynamic> json) =>
      ProviderOrderLists(
        items: List<dynamic>.from(json["Items"].map((x) => x)),
        count: json["Count"],
        scannedCount: json["ScannedCount"],
      );

  Map<String, dynamic> toJson() => {
        "Items": List<dynamic>.from(items.map((x) => x)),
        "Count": count,
        "ScannedCount": scannedCount,
      };
}
