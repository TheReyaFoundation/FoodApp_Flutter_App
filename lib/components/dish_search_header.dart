import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:foodapp_master/screens/customer/location_search.dart';
import 'package:foodapp_master/utilities/constants.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class DishSearchHeader extends StatefulWidget {
  DishSearchHeader(
      {this.text,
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
      bool available = await speech.initialize(
          onStatus: (val) {},
          onError: (val) {
            searchInput.text = '';
            setState(() {
              _isListening = false;
            });
          });
      if (available) {
        setState(() {
          _isListening = true;
        });
        speech.listen(onResult: (val) {
          searchInput.text = val.recognizedWords;
          widget.onSearch(val.recognizedWords);
          setState(() {
            _isListening = false;
          });
        });
      } else {
        print("The user has denied the use of speech recognition.");
      }
    } else {
      // some time later...
      speech.stop();
      setState(() {
        _isListening = false;
      });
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
                icon: _isListening == false
                    ? Icon(
                        Icons.keyboard_voice,
                        color: kBlackIconColor,
                      )
                    : SpinKitDoubleBounce(
                        color: kCustomerPrimaryColor,
                        size: 40.0,
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
