import 'package:flutter/material.dart';
import 'package:cricview/utilities/size_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cricview/models/circ_view_home_model_news_post.dart';
import 'package:cricview/screens/cricview/CricviewHome/view_news_screen.dart';

class NewsCard extends StatelessWidget {

  final CircViewHomeModelNewsPost latestPost;
  NewsCard({this.latestPost});

  @override
  Widget build(BuildContext context) {

    SizeConfig().init(context);
    return GestureDetector(
      onTap: (){
        Navigator.pushNamed(context, ViewNewsScreen.id,arguments: latestPost);
      },
      child: Container(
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
                  imageUrl: latestPost.urlToImage ?? "",
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.symmetric(vertical: SizeConfig.blockSizeVertical * 1,horizontal:SizeConfig.blockSizeHorizontal * 2, ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("${latestPost.title.replaceAll(RegExp(r'Â'),'')}", //.replaceAll(RegExp(r'[^\w\s]+'),'')}"Â
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Spacer(),
                    Expanded(
                      child: Text("${latestPost.publishedAt.toString().substring(11,16)} | ${latestPost.publishedAt.toString().substring(0,10)}",
                        style: TextStyle(
                            color: Colors.black
                        ),),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
