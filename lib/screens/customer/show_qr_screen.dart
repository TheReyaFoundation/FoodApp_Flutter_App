import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:cricview/components/order_item_card.dart';
import 'package:cricview/models/dish_model.dart';
import 'package:cricview/services/dish.dart';
import 'package:cricview/services/order.dart';
import 'package:cricview/utilities/constants.dart';
import 'package:map_launcher/map_launcher.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cricview/components/small_chip.dart';
import 'package:timelines/timelines.dart';
import 'package:cricview/utilities/size_config.dart';
import 'addReview.dart';
import 'return.dart';

class ShowQRScreen extends StatelessWidget {
  final String userOrderId;
  final String orderId;
  final String status;

  const ShowQRScreen(
      {Key key,
      @required this.userOrderId,
      @required this.orderId,
      @required this.status})
      : super(key: key);

  void _openMap(DishModel dish) async {
    final availableMaps = await MapLauncher.installedMaps;

    await availableMaps.first.showMarker(
      coords: Coords(double.parse(dish.pickupLocation.lat),
          double.parse(dish.pickupLocation.long)),
      title: dish.supplyLocation,
    );
  }

  Color _getColor(String status) {
    if (status == 'captured') {
      return Colors.green;
    } else if (status == 'picked') {
      return Colors.grey;
    } else if (status == 'COD' || status == 'created') {
      return Colors.orange;
    } else if (status == 'partialPicked') {
      return Colors.green.shade300;
    } else {
      return Colors.red;
    }
  }

  String _getStatus(String status) {
    print(status);
    if (status == 'captured') {
      return 'Order Placed';
    } else if (status == 'COD' || status == 'created') {
      return 'COD';
    } else if (status == 'picked') {
      return 'PICKED';
    } else if (status == 'partialPicked') {
      return 'Partial Picked';
    } else {
      return 'FAILED';
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    SizeConfig().init(context);
    return Scaffold(
      body: SingleChildScrollView(
        child: SafeArea(
          child: Center(
            child: Container(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 30.0),
                  Text(
                    'Show this code while\n picking up your order'
                        .toUpperCase(),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ).tr(),
                  SizedBox(height: 20.0),
                  Container(
                    constraints: BoxConstraints(maxHeight: 300),
                    child: QrImage(
                      data: userOrderId,
                      version: QrVersions.auto,
                      size: screenSize.width * 0.7,
                    ),
                  ),
                  SizedBox(height: 10.0),
                  Text(
                    'Order id: $userOrderId',
                    style: TextStyle(
                        fontSize: 15.0,
                        fontFamily: 'Calibre',
                        fontWeight: FontWeight.w500),
                  ),
                  SizedBox(height: 10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Order status: ',
                        style: TextStyle(
                            fontSize: 15.0,
                            fontFamily: 'Calibre',
                            fontWeight: FontWeight.w500),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 5.0),
                        child: SmallChip(
                          label: _getStatus(status),
                          color: _getColor(status),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 30.0),
                  Container(
                    child: FutureBuilder(
                      future: Order().getOrderDetailForConsumer(orderId),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          print('133****///---');
                          print(snapshot.data);
                          Map data = snapshot.data['products'];
                          print(135);
                          print(data.values.toList());
                          List orders = [];
                          data.forEach((key, value) {
                            print(value);
                            // if(value is Map){
                            //   value.forEach((k,v){
                            //     print('we r correct');
                            //     orders.add(v);
                            //   });
                            // }else{
                            orders.add(value);
                            // }
                          });
                          // List orders = data.values.toList();
                          print(136);
                          print(orders);
                          List orderIds = [];
                          // orders.forEach((element) {
                          //   orderIds.add(element.keys.toString().replaceAll('(','').replaceAll(')', ''));
                          // });
                          // orderIds = orderIds.join(',').replaceAll(' ', '').split(',');
                          // List orderIds = orders[0].keys.toList();
                          print('137****///---');
                          print(orders);
                          print('138****///---');
                          print(orderIds);
                          List orderKey = [];
                          orders.forEach((element) {
                            print('element');
                            print(element);
                            element.forEach((k, v) {
                              print(v);
                              orderIds.add(k);
                              orderKey.add(v);
                            });
                          });
                          return Column(
                            children: List.generate(orderIds.length, (index) {
                              print('149 index');
                              print(index);
                              print(orderIds[index]);
                              return FutureBuilder(
                                future: Dish().getDish(orderIds[index]),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.done) {
                                    DishModel dish = snapshot.data;
                                    var dishData = orderKey[
                                        index]; //orders[index].values.toList();
                                    print('149****');
                                    print(dishData);
                                    print(dishData['price']);
                                    print(dishData['count']);
                                    return Container(
                                      // width: screenSize.width * 0.8,
                                      margin: EdgeInsets.symmetric(
                                          horizontal:
                                              SizeConfig.blockSizeHorizontal *
                                                  5),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              OrderItemCard(
                                                dish: dish,
                                                price: dishData['price']
                                                    .toString(),
                                                count: dishData['count']
                                                    .toString(),
                                                status: status,
                                                showStatus: false,
                                              ),
                                              IconButton(
                                                icon: FaIcon(
                                                  FontAwesomeIcons.directions,
                                                  color: kCustomerPrimaryColor,
                                                ),
                                                onPressed: () {
                                                  print(orders);
                                                  print(orders[0].keys);
                                                  print(orders[0]
                                                      .keys
                                                      .toList()[index]);
                                                  print(orderId);
                                                  print(orderKey);
                                                  print(orderKey[index]);
                                                  print(orders[0]
                                                      [orderIds[index]]);
                                                  _openMap(dish);
                                                },
                                              )
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceAround,
                                            children: [
                                              FlatButton(
                                                color: Colors.purple,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: SizeConfig
                                                            .blockSizeHorizontal *
                                                        12,
                                                    vertical: SizeConfig
                                                            .blockSizeVertical *
                                                        1.5),
                                                onPressed: () {
                                                  Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              AddReview(
                                                                  orderKey[
                                                                      index],
                                                                  orders[index]
                                                                          .keys
                                                                          .toList()[
                                                                      index]))); //orders[0][orderIds[index]]
                                                },
                                                child: Center(
                                                  child: Text(
                                                    'Add Review',
                                                    style: TextStyle(
                                                      fontSize: SizeConfig
                                                              .blockSizeVertical *
                                                          1.8,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              OutlineButton(
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: SizeConfig
                                                            .blockSizeHorizontal *
                                                        12,
                                                    vertical: SizeConfig
                                                            .blockSizeVertical *
                                                        1.5),
                                                onPressed: () {
                                                  Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              Return()));
                                                },
                                                child: Center(
                                                  child: Text(
                                                    'Return Product',
                                                    style: TextStyle(
                                                      fontSize: SizeConfig
                                                              .blockSizeVertical *
                                                          1.8,
                                                      color: Colors.purple,
                                                    ),
                                                  ),
                                                ),
                                                disabledBorderColor:
                                                    Colors.purple,
                                                highlightedBorderColor:
                                                    Colors.purple,
                                              ),
                                            ],
                                          ),
                                          Divider(),
                                        ],
                                      ),
                                    );
                                  } else {
                                    return Center(
                                        child: CircularProgressIndicator());
                                  }
                                },
                              );
                            }),
                          );
                        } else {
                          return CircularProgressIndicator();
                        }
                      },
                    ),
                  ),
                  Center(
                    child: Container(
                      width: 360.0,
                      child: Card(
                        margin: EdgeInsets.all(20.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: _OrderTitle(
                                orderInfo: _data(1),
                              ),
                            ),
                            Divider(height: 1.0),
                            _DeliveryProcesses(
                                processes: _data(1).deliveryProcesses),
                            Divider(height: 1.0),
                            Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: _OnTimeBar(driver: _data(1).driverInfo),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  FlatButton.icon(
                    icon: Icon(Icons.arrow_back),
                    label: Text('BACK'),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  SizedBox(height: 30.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrderTitle extends StatelessWidget {
  const _OrderTitle({
    Key key,
    @required this.orderInfo,
  })  : assert(orderInfo != null),
        super(key: key);

  final _OrderInfo orderInfo;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Delivery #${orderInfo.id}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        Spacer(),
        Text(
          '${orderInfo.date.day}/${orderInfo.date.month}/${orderInfo.date.year}',
          style: TextStyle(
            color: Color(0xffb6b2b2),
          ),
        ),
      ],
    );
  }
}

class _DeliveryProcesses extends StatelessWidget {
  const _DeliveryProcesses({Key key, @required this.processes})
      : assert(processes != null),
        super(key: key);

  final List<_DeliveryProcess> processes;

  @override
  Widget build(BuildContext context) {
    return DefaultTextStyle(
      style: TextStyle(
        color: Color(0xff9b9b9b),
        fontSize: 12.5,
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 20.0),
        child: FixedTimeline.tileBuilder(
          theme: TimelineThemeData(
            nodePosition: 0,
            color: Theme.of(context).primaryColor,
            indicatorTheme: IndicatorThemeData(
              position: 0,
              size: 40.0,
            ),
            connectorTheme: ConnectorThemeData(
              thickness: 6,
            ),
          ),
          builder: TimelineTileBuilder.connected(
            connectionDirection: ConnectionDirection.before,
            itemCount: processes.length - 1,
            contentsBuilder: (_, index) {
              if (processes[index].isCompleted) return null;

              return Padding(
                padding: EdgeInsets.all(
                    (MediaQuery.of(context).size.height / 100) * 1),
                child: Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Text(
                        processes[index].name,
                        style: DefaultTextStyle.of(context).style.copyWith(
                              fontSize: 18.0,
                            ),
                      ),
                    ),
                  ),
                ),
              );
            },
            indicatorBuilder: (_, index) {
              if (processes[index].isCompleted) {
                return ContainerIndicator(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.2,
                    width: MediaQuery.of(context).size.height * 0.2,
                    color: Colors.grey,
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12.0,
                    ),
                  ),
                );
              } else {
                return ContainerIndicator(
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.2,
                    width: MediaQuery.of(context).size.height * 0.2,
                    color: Theme.of(context).primaryColor,
                    child: Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 12.0,
                    ),
                  ),
                );
              }
            },
            connectorBuilder: (_, index, ___) => SizedBox(
              height: 60,
              child: SolidLineConnector(
                color: processes[index].isCompleted
                    ? Theme.of(context).primaryColor
                    : null,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OnTimeBar extends StatelessWidget {
  const _OnTimeBar({Key key, @required this.driver})
      : assert(driver != null),
        super(key: key);

  final _DriverInfo driver;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Builder(
          builder: (context) => MaterialButton(
            onPressed: () {
              Scaffold.of(context).showSnackBar(
                SnackBar(
                  content: Text('On-time!'),
                ),
              );
            },
            elevation: 0,
            shape: StadiumBorder(),
            color: Theme.of(context).primaryColor,
            textColor: Colors.white,
            child: Text('On-time'),
          ),
        ),
        Spacer(),
        Text(
          'Delivered With\nBlueDart',
          textAlign: TextAlign.center,
        ),
        SizedBox(width: 12.0),
      ],
    );
  }
}

_OrderInfo _data(int id) => _OrderInfo(
      id: id,
      date: DateTime.now(),
      driverInfo: _DriverInfo(
        name: 'Philipe',
        thumbnailUrl:
            'https://i.pinimg.com/originals/08/45/81/084581e3155d339376bf1d0e17979dc6.jpg',
      ),
      deliveryProcesses: [
        _DeliveryProcess(
          'Ordered',
        ),
        _DeliveryProcess(
          'In Transit',
        ),
        _DeliveryProcess(
          'Out For Delivery',
        ),
        _DeliveryProcess(
          'Completed',
        ),
        _DeliveryProcess.complete(),
      ],
    );

class _OrderInfo {
  const _OrderInfo({
    @required this.id,
    @required this.date,
    @required this.driverInfo,
    @required this.deliveryProcesses,
  });

  final int id;
  final DateTime date;
  final _DriverInfo driverInfo;
  final List<_DeliveryProcess> deliveryProcesses;
}

class _DriverInfo {
  const _DriverInfo({
    @required this.name,
    this.thumbnailUrl,
  });

  final String name;
  final String thumbnailUrl;
}

class _DeliveryProcess {
  const _DeliveryProcess(
    this.name, {
    this.messages = const [],
  });

  const _DeliveryProcess.complete()
      : this.name = 'Done',
        this.messages = const [];

  final String name;
  final List<_DeliveryMessage> messages;

  bool get isCompleted => name == 'Done';
}

class _DeliveryMessage {
  const _DeliveryMessage(this.createdAt, this.message);

  final String createdAt; // final DateTime createdAt;
  final String message;

  @override
  String toString() {
    return '$createdAt $message';
  }
}
