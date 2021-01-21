import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'package:liquid_progress_indicator/liquid_progress_indicator.dart';

class ModalProgressHUD extends StatelessWidget {

  final Widget progressIndicator =  Container(
      child: Center(child: Container(
        child: SizedBox(
          width: SizeConfig.blockSizeHorizontal * 40,
          height: SizeConfig.blockSizeHorizontal * 40,
          child: LiquidCircularProgressIndicator(
            value: 0.40, // Defaults to 0.5.
            valueColor: AlwaysStoppedAnimation(Color.fromRGBO(212, 14, 81,1)), // Defaults to the current Theme's accentColor.
            backgroundColor: Colors.white, // Defaults to the current Theme's backgroundColor.
            borderColor: Color.fromRGBO(212, 14, 81,1),
            borderWidth: 5.0,
            direction: Axis.vertical, // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/icons/ng_logo.png",
                  width: SizeConfig.blockSizeHorizontal * 25,),
                Text("Loading...",
                  style: TextStyle(
                    fontSize: SizeConfig.blockSizeVertical * 3,
                    color: Colors.grey[400],
                  ),),
              ],
            ),
          ),
        ),
      )));

  final bool inAsyncCall;
  final double opacity;
  final Color color;
  final Offset offset;
  final bool dismissible;
  final Widget child;

  ModalProgressHUD({
    Key key,
    @required this.inAsyncCall,
    this.opacity = 0.3,
    this.color = Colors.grey,
    this.offset,
    this.dismissible = false,
    @required this.child,
  })  : assert(child != null),
        assert(inAsyncCall != null),
        super(key: key);

  @override
  Widget build(BuildContext context) {
    List<Widget> widgetList = [];
    widgetList.add(child);
    if (inAsyncCall) {
      Widget layOutProgressIndicator;
      if (offset == null)
        layOutProgressIndicator = Center(child: progressIndicator);
      else {
        layOutProgressIndicator = Positioned(
          child: progressIndicator,
          left: offset.dx,
          top: offset.dy,
        );
      }
      final modal = [
        new Opacity(
          child: new ModalBarrier(dismissible: dismissible, color: color),
          opacity: opacity,
        ),
        layOutProgressIndicator
      ];
      widgetList += modal;
    }
    return new Stack(
      children: widgetList,
    );
  }

  static Widget loadingWidget(){
    return Container(
        child: Center(child: Container(
          child: SizedBox(
            width: SizeConfig.blockSizeHorizontal * 40,
            height: SizeConfig.blockSizeHorizontal * 40,
            child: LiquidCircularProgressIndicator(
              value: 0.40, // Defaults to 0.5.
              valueColor: AlwaysStoppedAnimation(Color.fromRGBO(212, 14, 81,1)), // Defaults to the current Theme's accentColor.
              backgroundColor: Colors.white, // Defaults to the current Theme's backgroundColor.
              borderColor: Color.fromRGBO(212, 14, 81,1),
              borderWidth: 5.0,
              direction: Axis.vertical, // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
              center: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset("assets/icons/ng_logo.png",
                    width: SizeConfig.blockSizeHorizontal * 25,),
                  Text("Loading...",
                    style: TextStyle(
                      fontSize: SizeConfig.blockSizeVertical * 3,
                      color: Colors.grey[400],
                    ),),
                ],
              ),
            ),
          ),
        )));
  }

}

Widget loadingWidget(){
  return Container(
      child: Center(child: Container(
        child: SizedBox(
          width: SizeConfig.blockSizeHorizontal * 40,
          height: SizeConfig.blockSizeHorizontal * 40,
          child: LiquidCircularProgressIndicator(
            value: 0.40, // Defaults to 0.5.
            valueColor: AlwaysStoppedAnimation(Color.fromRGBO(212, 14, 81,1)), // Defaults to the current Theme's accentColor.
            backgroundColor: Colors.white, // Defaults to the current Theme's backgroundColor.
            borderColor: Color.fromRGBO(212, 14, 81,1),
            borderWidth: 5.0,
            direction: Axis.vertical, // The direction the liquid moves (Axis.vertical = bottom to top, Axis.horizontal = left to right). Defaults to Axis.vertical.
            center: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset("assets/icons/ng_logo.png",
                  width: SizeConfig.blockSizeHorizontal * 25,),
                Text("Loading...",
                  style: TextStyle(
                    fontSize: SizeConfig.blockSizeVertical * 3,
                    color: Colors.grey[400],
                  ),),
              ],
            ),
          ),
        ),
      )));
}