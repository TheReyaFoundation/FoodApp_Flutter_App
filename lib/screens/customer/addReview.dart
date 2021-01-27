import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:foodapp_master/components/upload_box.dart';
import 'package:strings/strings.dart';
import 'package:foodapp_master/services/review_ratings_service.dart';
import 'package:foodapp_master/models/dish_model.dart';
import 'package:foodapp_master/components/dish_thumbnail_box.dart';
import 'package:foodapp_master/utilities/shared_pref/shared_pref_util.dart';
import 'package:toast/toast.dart';

class AddReview extends StatefulWidget {

  final DishModel item;
  AddReview(this.item);

  @override
  _AddReviewState createState() => _AddReviewState();
}

class _AddReviewState extends State<AddReview> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  double rating = 1.0;

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final double blockHeight = MediaQuery.of(context).size.height / 100;
    return Scaffold(
      appBar: AppBar(
        title: Text(camelize('history')),
      ),
      body: ListView(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
              children: [
                DishThumbnailBox(
                    imagePath: widget.item.images != null && widget.item.images.length > 0
                        ? widget.item.images[0]
                        : null,
                    isVeg: widget.item.foodType == 'veg' ? true : false,
                    isNonVeg: widget.item.foodType == 'non-veg' ? true : false),
                SizedBox(
                  width: blockHeight * 1.5,
                ),
                Expanded(
                  child: Container(
                    height: screenSize.height / 8,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.item.productName}',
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
                                  setState(() {
                                    rating = value;
                                  });
                                })),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Divider(
            thickness: 2,
          ),
          // Padding(
          //   padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          //   child: Text(
          //     'Add a Photo or Video',
          //     style: TextStyle(
          //       fontSize: blockHeight * 2.5,
          //       color: Colors.black,
          //       fontWeight: FontWeight.w600,
          //     ),
          //   ),
          // ),
          // Padding(
          //   padding: const EdgeInsets.symmetric(horizontal: 8.0),
          //   child: Text(
          //     'Shoppers find images and videos more helpful than text alone',
          //     style: TextStyle(
          //       fontSize: blockHeight * 2,
          //     ),
          //   ),
          // ),
          // Padding(
          //   padding: const EdgeInsets.fromLTRB(20.0, 10.0, 20.0, 10.0),
          //   child: UploadBox(
          //     height: blockHeight * 8,
          //   ),
          // ),
          // Divider(
          //   thickness: 2,
          // ),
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
              controller: descriptionController,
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
              controller: titleController,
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
                      String userId = PreferenceUtils.getString('customerId');
                      if(titleController.text.isNotEmpty && descriptionController.text.isNotEmpty){
                        ReviewRatingHandler.createReview({
                          "userId" : "$userId",
                          "productId": "${widget.item.productOfferingId}",
                          "rating": "$rating",
                          "review": "${titleController.text}",
                          "description": "${descriptionController.text}"
                        });
                        Navigator.of(context).pop();
                        Toast.show("Response has been recorded", context,duration: 3);
                      }
                      else{
                        Toast.show("Please Fill all details", context,duration: 3);
                      }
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
