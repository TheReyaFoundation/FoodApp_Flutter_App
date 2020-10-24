import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

enum Area { local, global }

class ChefOrderScreenForWeb extends StatefulWidget {
  ChefOrderScreenForWeb({@required this.dishList});
  final dishList;

  @override
  _ChefOrderScreenForWebState createState() => _ChefOrderScreenForWebState();
}

class _ChefOrderScreenForWebState extends State<ChefOrderScreenForWeb> {
  PageController _areaPageController = PageController();
  var _selectedPage = Area.local;

  void _togglePage() {
    setState(() {
      if (_selectedPage == Area.local) {
        _selectedPage = Area.global;
        _areaPageController.animateToPage(1,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOutQuint);
      } else {
        _selectedPage = Area.local;
        _areaPageController.animateToPage(0,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeInOutQuint);
      }
    });
  }

  void _togglePageTabs(index) {
    setState(() {
      if (index == 0) {
        _selectedPage = Area.local;
        _areaPageController.jumpToPage(0);
      } else {
        _selectedPage = Area.global;
        _areaPageController.jumpToPage(1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            Container(
              width: screenSize.width * 0.2,
              height: double.infinity,
            ),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
              width: screenSize.width * 0.8,
              height: double.infinity,
              color: Colors.grey.shade100,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'All Orders',
                    style: kHeadTextStyle,
                  ).tr(),
                  Row(
                    children: [
                      FlatButton(
                        onPressed: () {
                          _togglePageTabs(0);
                        },
                        color:
                            _selectedPage == Area.local ? kPrimaryColor : null,
                        shape: RoundedRectangleBorder(
                            side: BorderSide(color: kPrimaryColor, width: 1.0)),
                        child: Text(
                          'Local',
                          style: TextStyle(
                              color: _selectedPage == Area.local
                                  ? Colors.white
                                  : null),
                        ),
                      ),
                      FlatButton(
                        onPressed: () {
                          _togglePageTabs(1);
                        },
                        color:
                            _selectedPage == Area.global ? kPrimaryColor : null,
                        shape: RoundedRectangleBorder(
                            side: BorderSide(color: kPrimaryColor, width: 1.0)),
                        child: Text(
                          'Global',
                          style: TextStyle(
                              color: _selectedPage == Area.global
                                  ? Colors.white
                                  : null),
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView(
                      controller: _areaPageController,
                      children: [Text('Page1'), Text('Page2')],
                    ),
                  )
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
