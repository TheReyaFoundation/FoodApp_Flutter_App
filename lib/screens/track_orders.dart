import 'package:flutter/material.dart';
import 'package:timelines/timelines.dart';
import 'package:foodapp_master/utilities/size_config.dart';

class PackageDeliveryTrackingPage extends StatelessWidget {

  static final id = "track_orders_screen";

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('Package Delivery Tracking'),
      ),
      body: ListView(
        children: [
          Container(
            margin: EdgeInsets.all(20),
              child: Image.asset("assets/images/courier.png")),
          SizedBox(
            height: SizeConfig.blockSizeVertical * 2,
          ),
          Center(
            child: Container(
              width: SizeConfig.blockSizeHorizontal * 90,
              child: Card(
                // margin: EdgeInsets.all(20.0),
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
                    _DeliveryProcesses(processes: _data(1).deliveryProcesses),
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
        ],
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
            itemCount: processes.length-1,
            contentsBuilder: (_, index) {
              if (processes[index].isCompleted) return null;

              return Padding(
                padding: EdgeInsets.all((MediaQuery.of(context).size.height/100)*1),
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
                color: processes[index].isCompleted ? Theme.of(context).primaryColor : null,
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

