import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:strings/strings.dart';

class AddReview extends StatefulWidget {
  @override
  _AddReviewState createState() => _AddReviewState();
}

class _AddReviewState extends State<AddReview> {

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double blockHeight = MediaQuery.of(context).size.height / 100;
    return Scaffold(
      appBar: AppBar(
        title: Text(camelize('history')),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                Container(
                    height: screenSize.height / 8,
                    width: screenSize.width / 3.5,
                    child: Image.asset(
                      'assets/images/no-dish-image-customer.png',
                      fit: BoxFit.fill,
                    )),
                SizedBox(
                  width: blockHeight * 1.5,
                ),
                Container(
                  height: screenSize.height / 8,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Product Name',
                        style: TextStyle(
                          fontSize: blockHeight * 2.5,
                        ),
                      ),
                      Container(
                          height: screenSize.height / 18,
                          child: RatingBar(
                              initialRating: 1,
                              allowHalfRating: true,
                              itemCount: 5,
                              itemSize: 40,
                              ratingWidget: RatingWidget(
                                  full: Icon(
                                    Icons.star,
                                    color: Colors.amber,
                                  ),
                                  half: Icon(
                                    Icons.star_half,
                                    color: Colors.amber,
                                  ),
                                  empty: Icon(
                                    Icons.star_outline,
                                    color: Colors.amber,
                                  )),
                              onRatingUpdate: (value){

                              })),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Divider(
            thickness: 2,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Text(
              'Add a Photo or Video',
              style: TextStyle(
                fontSize: blockHeight * 2.5,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              'Shoppers find images and videos more helpful than text alone',
              style: TextStyle(
                fontSize: blockHeight * 2,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
            child: UploadBox(
              height: blockHeight * 8,
            ),
          ),
          Divider(
            thickness: 2,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Text(
              'Add a written review',
              style: TextStyle(
                fontSize: blockHeight * 2.5,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
            child: TextField(
              keyboardType: TextInputType.multiline,
              minLines: null,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'What did you like or dislike about the product? \n What did you use the product for?',
                hintStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4.0)),
                ),
              ),
            ),
          ),
          Divider(
            thickness: 2,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: Text(
              'Add a Title',
              style: TextStyle(
                fontSize: blockHeight * 2.5,
                color: Colors.black,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: TextField(
              minLines: null,
              maxLines: 1,
              decoration: InputDecoration(
                hintText: 'What\'s most important to know?',
                hintStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(4.0)),
                ),
              ),
            ),
          ),
          Builder(
            builder: (BuildContext context) {
              return Padding(
                padding: const EdgeInsets.all(10.0),
                child: Center(
                  child: GestureDetector(
                    onTap: (){
                      final snackBar = SnackBar(content: Text('Service not available yet'));
                      Scaffold.of(context).showSnackBar(snackBar);
                    },
                    child: Container(
                      height: blockHeight * 7,
                      width: screenSize.width/1.2,
                      child: Center(
                        child: Text(
                          'SUBMIT',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: blockHeight*3
                          ),
                        ),
                      ),
                      decoration: BoxDecoration(
                        color: Color.fromRGBO(71, 17, 74,1),
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
