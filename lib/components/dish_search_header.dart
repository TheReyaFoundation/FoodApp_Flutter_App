import 'package:flutter/material.dart';
import 'package:foodapp_master/screens/customer/location_search.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class DishSearchHeader extends StatefulWidget {
  DishSearchHeader(
      {@required this.text,
      @required this.onSearch,
      this.onTap,
      this.onVoiceSearch,
      this.icon});
  final String text;
  final Function(String value) onSearch;
  final Function onTap;
  final Function onVoiceSearch;
  final IconData icon;

  @override
  _DishSearchHeaderState createState() => _DishSearchHeaderState();
}

class _DishSearchHeaderState extends State<DishSearchHeader> {
  var searchInput = TextEditingController();
  stt.SpeechToText speech;
  initState() {
    super.initState();
    speech = stt.SpeechToText();
  }

  bool _isListening = false;

  void _listen() async {
    if (!_isListening) {
      searchInput.text = 'listening...';
      bool available = await speech.initialize(onStatus: (val) {
        print(val);
      }, onError: (val) {
        print(val);
        searchInput.text = '';
      });
      if (available) {
        setState(() {
          _isListening = true;
        });
        speech.listen(onResult: (val) {
          searchInput.text = val.recognizedWords;
          widget.onSearch(val.recognizedWords);
        });
      } else {
        print("The user has denied the use of speech recognition.");
      }
    } else {
      setState(() {
        _isListening = false;
      });
      // some time later...
      speech.stop();
    }
  }

  TextField _buildSearchInput() {
    return TextField(
      controller: searchInput,
      style: kInputTextStyle,
      decoration: InputDecoration(
          contentPadding: EdgeInsets.symmetric(vertical: 15.0),
          hintText: 'Search',
          prefixIcon: GestureDetector(
            onTap: widget.onVoiceSearch,
            child: Icon(
              Icons.search,
              color: kBlackIconColor,
            ),
          ),
          border: InputBorder.none),
      onChanged: widget.onSearch,
    );
  }

  @override
  void dispose() {
    searchInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        FocusScopeNode currentFocus = FocusScope.of(context);

        if (!currentFocus.hasPrimaryFocus) {
          currentFocus.unfocus();
        }
      },
      child: Stack(
        overflow: Overflow.visible,
        children: [
          Container(
            width: screenSize.width,
            color: kCustomerPrimaryColor,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                    top: 20.0, right: 20.0, bottom: 50.0, left: 20.0),
                child: Row(
                  children: [
                    Container(
                      width: 50.0,
                      child: Image.asset('assets/images/logo-white@3x.png'),
                    ),
                    Spacer(),
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Row(
                        children: [
                          Text(
                            widget.text ?? 'loading',
                            style: TextStyle(
                              fontFamily: 'Calibre',
                              fontSize: 18.0,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 5.0),
                          Padding(
                            padding: EdgeInsets.only(bottom: 5.0),
                            child: Icon(
                              widget.icon,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // SizedBox(width: 20.0),
                    // Icon(
                    //   Icons.menu,
                    //   color: Colors.white,
                    //   size: 30.0,
                    // ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            width: screenSize.width,
            bottom: -30.0,
            child: Card(
              elevation: 6.0,
              margin: EdgeInsets.symmetric(horizontal: 20.0),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10.0),
                      child: _buildSearchInput(),
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.only(right: 10.0),
                    child: IconButton(
                      onPressed: _listen,
                      icon: Icon(
                        Icons.keyboard_voice,
                        color: kBlackIconColor,
                      ),
                    ),
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

// suffixIcon: IconButton(
// onPressed: _listen,
// icon: Icon(
// Icons.keyboard_voice,
// color: kBlackIconColor,
// ),
// ),
