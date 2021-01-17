import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:foodapp_master/utilities/size_config.dart';
import 'package:cached_network_image/cached_network_image.dart';

class CricViewHomeIndex extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return SingleChildScrollView(
      child: Container(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Theme.of(context).primaryColor,
              height: SizeConfig.blockSizeVertical * 30,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    margin: EdgeInsets.only(left: 10),
                    child: Row(
                      children: [
                        Text("Cricview",style: TextStyle(
                          color: Colors.white
                        ),),
                        Spacer(),
                        IconButton(
                          onPressed: (){

                          },
                            icon: Icon(Icons.eighteen_mp,color: Colors.white)
                        ),
                        IconButton(
                            onPressed: (){

                            },
                            icon: Icon(Icons.eighteen_mp,color: Colors.white)
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: SizeConfig.blockSizeVertical* 2,),
                  Container(
                    height:SizeConfig.blockSizeVertical * 20,
                    margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12)
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        CircleAvatar(
                          radius: 50,
                        ),

                        CircleAvatar(
                          radius: 50,
                        ),
                      ],
                    ),
                  )
                ],
              ),
            ),

            SizedBox(height: SizeConfig.blockSizeVertical * 2,),

            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("NEWS",
                    style: TextStyle(
                        color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 3
                    ),),
                  Text("Get all your updates here",
                    style: TextStyle(
                        // color: Colors.black,
                        fontSize: SizeConfig.blockSizeVertical * 2
                    ),),

                  Container(
                    margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1),
                    height: SizeConfig.blockSizeHorizontal * 25,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey[200]
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(10),bottomLeft: Radius.circular(10)),
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(10),bottomLeft: Radius.circular(10)),
                              color: Colors.black,
                            ),
                            width: SizeConfig.blockSizeHorizontal * 25,
                            height: SizeConfig.blockSizeHorizontal * 25,
                            child: CachedNetworkImage(
                              fit: BoxFit.fill,
                              imageUrl: "https://images.theconversation.com/files/318602/original/file-20200304-66112-1hru0qb.jpg?ixlib=rb-1.1.0&rect=0%2C18%2C3164%2C2084&q=45&auto=format&w=926&fit=clip",
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1,horizontal:SizeConfig.blockSizeHorizontal * 2, ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("May 18, 2019 — class SizeConfig {}. We need to import  in order to use a very convenient class in Flutter that'\s called MediaQueryData which holds ...Youve visited this page many times. Last visit: 27/12/20",
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Spacer(),
                                Text("12:57pm | 15 January 2021",
                                style: TextStyle(
                                  color: Colors.black
                                ),)
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1),
                    height: SizeConfig.blockSizeHorizontal * 25,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: Colors.grey[200]
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.only(topLeft: Radius.circular(10),bottomLeft: Radius.circular(10)),
                          child: Container(
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(topLeft: Radius.circular(10),bottomLeft: Radius.circular(10)),
                              color: Colors.black,
                            ),
                            width: SizeConfig.blockSizeHorizontal * 25,
                            height: SizeConfig.blockSizeHorizontal * 25,
                            child: CachedNetworkImage(
                              fit: BoxFit.fill,
                              imageUrl: "https://images.theconversation.com/files/318602/original/file-20200304-66112-1hru0qb.jpg?ixlib=rb-1.1.0&rect=0%2C18%2C3164%2C2084&q=45&auto=format&w=926&fit=clip",
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1,horizontal:SizeConfig.blockSizeHorizontal * 2, ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("May 18, 2019 — class SizeConfig {}. We need to import  in order to use a very convenient class in Flutter that'\s called MediaQueryData which holds ...Youve visited this page many times. Last visit: 27/12/20",
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Spacer(),
                                Text("12:57pm | 15 January 2021",
                                style: TextStyle(
                                  color: Colors.black
                                ),)
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),

                  FlatButton(
                    onPressed: () {  },
                    child: Row(
                      children: [
                        Text("View More",style: TextStyle(
                          color: Theme.of(context).primaryColor
                        ),),
                        SizedBox(width: 10,),
                        Icon(Icons.arrow_forward,color: Theme.of(context).primaryColor)
                      ],
                    ),

                  )

                ],
              ),
            ),

            SizedBox(height: SizeConfig.blockSizeVertical * 2,),

            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
              child: Text("Featured Videos",
                style: TextStyle(
                    color: Colors.black,
                    fontSize: SizeConfig.blockSizeVertical * 3
                ),),
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeVertical * 2),
              child: Text("Watch all of your favorite videos",
                style: TextStyle(
                    // color: Colors.grey,
                    fontSize: SizeConfig.blockSizeVertical * 2
                ),),
            ),


            Container(
              margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 2,),
              child: CarouselSlider(
                options: CarouselOptions(
                  height: 200.0,
                  aspectRatio: 16/9,
                  viewportFraction: 0.8,
                  initialPage: 0,
                  autoPlay: true,
                  autoPlayInterval: Duration(seconds: 3),
                  autoPlayAnimationDuration: Duration(seconds: 1),
                  autoPlayCurve: Curves.fastOutSlowIn,
                  enlargeCenterPage: true,
                ),
                items: [1,2,3,4,5].map((i) {
                  return Builder(
                    builder: (BuildContext context) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: MediaQuery.of(context).size.width,
                          margin: EdgeInsets.symmetric(horizontal: 5.0),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child:  CachedNetworkImage(
                            fit: BoxFit.fill,
                            imageUrl: "https://images.theconversation.com/files/318602/original/file-20200304-66112-1hru0qb.jpg?ixlib=rb-1.1.0&rect=0%2C18%2C3164%2C2084&q=45&auto=format&w=926&fit=clip",
                          ),
                        ),
                      );
                    },
                  );
                }).toList(),
              ),
            ),

            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
              height: SizeConfig.blockSizeVertical * 23,
              width: SizeConfig.screenWidth,
              color: Colors.green,
              child:  CachedNetworkImage(
                fit: BoxFit.fill,
                imageUrl: "https://cdn.mos.cms.futurecdn.net/28jYQVXGpn55UiSd7UmZRn-1024-80.jpg.webp",
              ),
            ),

            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
              height: SizeConfig.blockSizeVertical * 23,
              width: SizeConfig.screenWidth,
              color: Colors.green,
              child:  CachedNetworkImage(
                fit: BoxFit.fill,
                imageUrl: "https://fivethirtyeight.com/wp-content/uploads/2020/05/GettyImages-1161194037-1-e1589840315279.jpg?w=575",
              ),
            ),

            Container(
              margin: EdgeInsets.symmetric(horizontal: SizeConfig.blockSizeHorizontal * 5,vertical: SizeConfig.blockSizeVertical * 1),
              height: SizeConfig.blockSizeVertical * 23,
              width: SizeConfig.screenWidth,
              color: Colors.green,
              child:  CachedNetworkImage(
                fit: BoxFit.fill,
                imageUrl: "https://images.theconversation.com/files/318602/original/file-20200304-66112-1hru0qb.jpg?ixlib=rb-1.1.0&rect=0%2C18%2C3164%2C2084&q=45&auto=format&w=926&fit=clip",
              ),
            ),

          ],
        ),
      ),
    );
  }
}
