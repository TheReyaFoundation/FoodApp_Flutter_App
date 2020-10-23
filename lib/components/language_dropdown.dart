import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:foodapp_master/utilities/constants.dart';

class LanguageDropdown extends StatefulWidget {
  LanguageDropdown({this.textColor, this.dropdownColor});

  final Color textColor;
  final Color dropdownColor;
  @override
  _LanguageDropdownState createState() => _LanguageDropdownState();
}

class _LanguageDropdownState extends State<LanguageDropdown> {
  String selectedLanguage;

  List<String> languages = [
    'English',
    'हिंदी', //Hindi
    'বাংলা', //Bengali
    'ગુજરાતી', //Gujarati
    'ಕನ್ನಡ', //Kannada
    'తెలుగు', //Telugu
    'മലയാളം', //Malayalam
  ];

  void changeLanguage(BuildContext context, String value) {
    print(value);
    if (value == 'English') {
      context.locale = Locale('en', 'US');
    } else if (value == "हिंदी") {
      context.locale = Locale('hi', 'IN');
    } else if (value == "বাংলা") {
      context.locale = Locale('bn', 'IN');
    } else if (value == "ગુજરાતી") {
      context.locale = Locale('gu', 'IN');
    } else if (value == "ಕನ್ನಡ") {
      context.locale = Locale('kn', 'IN');
    } else if (value == "తెలుగు") {
      context.locale = Locale('te', 'IN');
    } else if (value == "മലയാളം") {
      context.locale = Locale('ml', 'IN');
    } else if (value == "தமிழ்") {
      context.locale = Locale('ta', 'IN');
    }
  }

  void getAndSwitchLanguage() {
    String languageCode = context.locale.toString().split('_')[0];
    switch (languageCode) {
      case 'en':
        {
          selectedLanguage = 'English';
        }
        break;
      case 'hi':
        {
          selectedLanguage = 'हिंदी';
        }
        break;
      case 'gu':
        {
          selectedLanguage = 'ગુજરાતી';
        }
        break;
      case 'bn':
        {
          selectedLanguage = 'বাংলা';
        }
        break;
      case 'kn':
        {
          selectedLanguage = 'ಕನ್ನಡ';
        }
        break;
      case 'te':
        {
          selectedLanguage = 'తెలుగు';
        }
        break;
      case 'ml':
        {
          selectedLanguage = 'മലയാളം';
        }
        break;
      case 'ta':
        {
          selectedLanguage = 'தமிழ்';
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    getAndSwitchLanguage();
    return Container(
      child: DropdownButton(
        value: selectedLanguage,
        iconEnabledColor: widget.textColor ?? Colors.white,
        dropdownColor: widget.dropdownColor ?? Colors.blueGrey,
        underline: SizedBox(),
        items: List.generate(
          languages.length,
          (index) => DropdownMenuItem(
            value: languages[index],
            child: Text(
              languages[index],
              style: TextStyle(color: widget.textColor ?? Colors.white),
            ),
          ),
        ),
        onChanged: (value) {
          changeLanguage(context, value);
        },
      ),
    );
  }
}
