import 'package:flutter/material.dart';

import '../utilities/constants.dart';

class UploadBox extends StatelessWidget {
  const UploadBox({super.key, required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: kUploadBackgroundColor,
        borderRadius: BorderRadius.circular(5),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.cloud_upload,
            color: kChefPrimaryColor,
            size: 35.0,
          ),
          SizedBox(width: 10.0),
          Text('Upload here')
        ],
      ),
    );
  }
}
