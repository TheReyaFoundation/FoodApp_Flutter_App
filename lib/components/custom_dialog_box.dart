import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import '../utilities/constants.dart';

class CustomDialogBox extends StatefulWidget {
  final String title, descriptions, text;
  final Function? function; // final Image img;
  final String? tagline;

  const CustomDialogBox({
    Key? key,
    required this.title,
    required this.descriptions,
    required this.text,
    this.function,
    this.tagline,

    // required this.img
  }) : super(key: key);

  @override
  _CustomDialogBoxState createState() => _CustomDialogBoxState();
}

class _CustomDialogBoxState extends State<CustomDialogBox>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  double _iconScale = 1;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
        duration: const Duration(milliseconds: 500), vsync: this);
    _animationController.addListener(() {
      if (mounted) {
        setState(() {
          _iconScale = 1.0 + _animationController.value * 0.4;
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.stop();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: contentBox(context),
    );
  }

  contentBox(context) {

    return Stack(
      children: <Widget>[
        Container(
          width: double.infinity,
          padding:
              const EdgeInsets.only(left: 35, top: 60, right: 35, bottom: 20),
          margin: const EdgeInsets.only(top: 45),
          decoration: BoxDecoration(
              shape: BoxShape.rectangle,
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black, offset: Offset(0, 10), blurRadius: 10),
              ]),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontFamily: 'Monopola',
                ),
              ),
              const SizedBox(
                height: 15,
              ),
              if (widget.tagline != null) ...[
                Text(
                  widget.tagline!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w200),
                ),
                const SizedBox(
                  height: 15,
                ),
              ],
              Text(
                widget.descriptions,
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(
                height: 22,
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: TextButton(
                    onPressed: () {
                      Navigator.pop(context, true);
                      if (widget.function != null) widget.function!();
                    },
                    child: Text(
                      widget.text,
                      style: const TextStyle(fontSize: 18, color: Colors.black),
                    )),
              ),
            ],
          ),
        ),
        Positioned(
          left: 20,
          right: 20,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 45,
            child: Transform.scale(
              scale: _iconScale,
              child: (widget.title.toLowerCase().contains('solfeggio') ==
                          true ||
                      widget.title.toLowerCase().contains('binaural') == true)
                  ? Hero(
                      tag: widget.title,
                      child: SvgPicture.asset(
                        'assets/icons/about_new.svg',
                        height: 60,
                        width: 60,
                        color: Colors.red,
                      ),
                    )
                  : (widget.title.toLowerCase().contains('login') == true)
                      ? Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 60.0,
                        )
                      : (widget.title.toLowerCase().contains('reminder') ==
                              true)
                          ? const Icon(
                              Icons.notifications,
                              color: Colors.amber,
                              size: 60.0,
                            )
                          : (widget.title.toLowerCase().contains('payment') ||
                                  widget.title
                                      .toLowerCase()
                                      .contains('permission')
                              ? Icon(
                                  Icons.error_outline,
                                  color:
                                      Theme.of(context).scaffoldBackgroundColor,
                                  size: 60.0,
                                )
                              : const Icon(
                                  Icons.favorite,
                                  color: Colors.red,
                                  size: 60.0,
                                )),
            ),
            // child: ClipRRect(
            //     borderRadius:
            //         BorderRadius.all(Radius.circular(45)),
            //     child: Image.asset("assets/model.jpeg")),
          ),
        ),
      ],
    );
  }
}
