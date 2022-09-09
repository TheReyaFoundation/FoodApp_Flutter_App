import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

import '../utilities/constants.dart';

class SearchHeader extends StatefulWidget {
  const SearchHeader(
      {super.key,
      this.text,
      required this.onSearch,
      this.onTap,
      this.onVoiceSearch,
      this.icon});
  final String? text;
  final Function(String value) onSearch;
  final Function? onTap;
  final Function? onVoiceSearch;
  final IconData? icon;

  @override
  State<SearchHeader> createState() => _SearchHeaderState();
}

class _SearchHeaderState extends State<SearchHeader> {
  var searchInput = TextEditingController();
  late stt.SpeechToText speech;

  @override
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
        // // // print("The user has denied the use of speech recognition.");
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
      decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(vertical: 15.0),
          hintText: 'Search'.tr(),
          prefixIcon: GestureDetector(
            onTap: () => widget.onVoiceSearch,
            child: const Icon(
              Icons.search,
              color: Colors.black54,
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
    // final Size screenSize = MediaQuery.of(context).size;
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
        margin: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: _buildSearchInput(),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 10.0),
              child: IconButton(
                onPressed: _listen,
                icon: _isListening == false
                    ? const Icon(
                        Icons.keyboard_voice,
                        color: kCustomerPrimaryColor,
                      )
                    : const SpinKitDoubleBounce(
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
