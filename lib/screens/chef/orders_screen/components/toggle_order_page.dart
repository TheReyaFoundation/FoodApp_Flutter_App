import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:easy_localization/easy_localization.dart';

enum Area { local, global }

class ToggleOrdersPage extends StatefulWidget {
  ToggleOrdersPage(
      {@required this.pageOne, @required this.pageTwo, this.bgColor});
  final Widget pageOne;
  final Widget pageTwo;
  final Color bgColor;

  @override
  _ToggleOrdersPageState createState() => _ToggleOrdersPageState();
}

class _ToggleOrdersPageState extends State<ToggleOrdersPage> {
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
      } else {
        _selectedPage = Area.global;
      }
    });
  }

  @override
  void dispose() {
    _areaPageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Size screenSize = MediaQuery.of(context).size;
    return Expanded(
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            children: [
              SizedBox(height: 15.0),
              Container(
                width: constraints.maxWidth > 700.0 ? 400.0 : null,
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: Stack(
                    children: [
                      InkWell(
                        onTap: _togglePage,
                        child: Container(
                          width: double.infinity,
                          height: 40.0,
                          decoration: BoxDecoration(
                            color:
                                widget.bgColor ?? Colors.blue.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Center(
                                    child: Text(
                                  'My Clients',
                                  style: theme.textTheme.bodyText2
                                      .copyWith(fontWeight: FontWeight.w400),
                                ).tr()),
                              ),
                              Expanded(
                                child: Center(
                                    child: Text(
                                  'All Users',
                                  style: theme.textTheme.bodyText2
                                      .copyWith(fontWeight: FontWeight.w400),
                                ).tr()),
                              )
                            ],
                          ),
                        ),
                        borderRadius: BorderRadius.circular(20.0),
                      ),
                      AnimatedAlign(
                        duration: Duration(milliseconds: 200),
                        alignment: _selectedPage == Area.local
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        child: Container(
                          width: screenSize.width * 0.5,
                          height: 40.0,
                          decoration: BoxDecoration(
                            color: kChefPrimaryColor,
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                          child: Center(
                              child: Text(
                            (_selectedPage == Area.local)
                                ? 'My Clients'
                                : 'All Users',
                            style: theme.textTheme.bodyText2.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w400),
                          ).tr()),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.0),
              Container(
                child: Expanded(
                  child: PageView(
                    onPageChanged: (index) {
                      _togglePageTabs(index);
                    },
                    controller: _areaPageController,
                    children: [widget.pageOne, widget.pageTwo],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
